// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get appName => 'Astute';

  @override
  String get plusName => 'Astute+';

  @override
  String get tabToday => 'Vandaag';

  @override
  String get tabExplore => 'Ontdek';

  @override
  String get tabProfile => 'Profiel';

  @override
  String couldNotSignInCarryOn(String label) {
    return 'Inloggen met $label is niet gelukt. Je kunt zonder account verder.';
  }

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get freezeKeptStreak => 'Een freeze heeft de reeks gered';

  @override
  String countWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'één',
      '2': 'twee',
      '3': 'drie',
      '4': 'vier',
      '5': 'vijf',
      '6': 'zes',
      '7': 'zeven',
      '8': 'acht',
      '9': 'negen',
      '10': 'tien',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String dayTitle(int n) {
    return 'Dag $n';
  }

  @override
  String shelfEyebrow(String word) {
    return 'DE $word VAN VANDAAG';
  }

  @override
  String get tapToFlip => 'TIK OM TE DRAAIEN';

  @override
  String get shareThisCard => 'Deze kaart delen';

  @override
  String get removeFromSaved => 'Uit bewaard halen';

  @override
  String get saveThisPill => 'Deze kaart bewaren';

  @override
  String get shareThisPill => 'Deze kaart delen';

  @override
  String get share => 'Delen';

  @override
  String cardOf(int k, int n) {
    return 'Kaart $k van $n';
  }

  @override
  String tomorrowsFiveOpenIn(String when) {
    return 'De vijf van morgen · over $when';
  }

  @override
  String topicOpensTomorrow(String topic, String when) {
    return 'Morgen: $topic · over $when';
  }

  @override
  String get exploreTodaysBest => 'Ontdek het beste van vandaag';

  @override
  String magicUnlock(int days) {
    return 'Probeer $days dagen gratis';
  }

  @override
  String get getPlus => 'Neem Astute+';

  @override
  String nothingInYet(String subject) {
    return 'Nog niets in $subject.';
  }

  @override
  String get here => 'dit deel';

  @override
  String get todaysShelf => 'De plank van vandaag';

  @override
  String get sameForEveryone => 'Voor iedereen hetzelfde, en alleen vandaag';

  @override
  String becauseSitsAtFull(String name) {
    return 'Omdat $name helemaal bovenaan staat';
  }

  @override
  String get olderFromTurnedUp =>
      'Oudere kaarten uit de vakken die je omhoog zette';

  @override
  String moreOn(String name) {
    return 'Meer over $name';
  }

  @override
  String get subjectReadMost => 'Het vak waar je het meest van las';

  @override
  String monthOf(String name) {
    return 'Een maand $name';
  }

  @override
  String get somewhereToStart => 'Een beginpunt dat niet vandaag is';

  @override
  String get searchEveryCard => 'Zoek in alle kaarten';

  @override
  String nothingForYet(String query) {
    return 'Nog niets voor ‘$query’.';
  }

  @override
  String matching(int n) {
    return '$n gevonden';
  }

  @override
  String get all => 'Alles';

  @override
  String get theArchive => 'Het archief';

  @override
  String results(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n resultaten',
      one: '1 resultaat',
    );
    return '$_temp0';
  }

  @override
  String cardsTapADay(int n) {
    return '$n kaarten. Tik op een dag om hem te openen.';
  }

  @override
  String get whatYouHaveCovered => 'Wat je hebt gehad';

  @override
  String searchNCards(int n) {
    return 'Zoek in $n kaarten';
  }

  @override
  String get cancel => 'Annuleren';

  @override
  String nCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten',
      one: '1 kaart',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => 'Gisteren';

  @override
  String get noPillsMatchFilter => 'Nog geen kaart past bij dat filter.';

  @override
  String nothingForTryTopic(String query) {
    return 'Niets voor ‘$query’. Probeer een vak.';
  }

  @override
  String get saved => 'Bewaard';

  @override
  String get removedFromSaved => 'Uit bewaard gehaald.';

  @override
  String get undo => 'Ongedaan maken';

  @override
  String get nothingKeptYet => 'Nog niets bewaard';

  @override
  String nInTopic(int n, String topic) {
    return '$n in $topic';
  }

  @override
  String get keepTheOnesYoullUse => 'Bewaar wat je echt gaat gebruiken';

  @override
  String get backToTodaysFive => 'Terug naar de vijf van vandaag';

  @override
  String get archive => 'Archief';

  @override
  String get yourWeek => 'Je week';

  @override
  String get nothingThisWeekYet =>
      'Nog niets deze week. Vijf kaarten zetten hem in gang.';

  @override
  String keptDaysOfSeven(int days) {
    return 'Gehaald — $days van de zeven dagen.';
  }

  @override
  String daysOfSevenFiveKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days van de zeven dagen.',
      one: '1 van de zeven dagen.',
    );
    return '$_temp0 Vijf houden de week.';
  }

  @override
  String get howSureAgainstHowRight => 'Hoe zeker, tegenover hoe goed';

  @override
  String get sureAndWrong => 'Zeker, en fout';

  @override
  String get worthGoingBackTo =>
      'De kaarten om naar terug te gaan. Fout zitten over iets waar je zeker van was is de enige goedkope manier om te ontdekken wat je echt gelooft.';

  @override
  String get whereThisIsGoing => 'Waar dit heen gaat';

  @override
  String ofNRight(int n) {
    return 'van $n goed';
  }

  @override
  String get sayHowSureOnMore =>
      'Zeg bij nog een paar hoe zeker je bent en de app vertelt je wat die zekerheid waard is.';

  @override
  String confidenceOff(int gap) {
    return 'Je zekerheid zat $gap punten naast wat je echt wist.';
  }

  @override
  String confidenceClosing(int gap, int before) {
    return 'Je zekerheid zat er $gap punten naast, tegen $before vorige week. Het gat sluit.';
  }

  @override
  String confidenceOpened(int gap, int before) {
    return 'Je zekerheid zat er $gap punten naast, tegen $before vorige week. Het gat is groter geworden.';
  }

  @override
  String nextRung(String name) {
    return 'Volgende: $name';
  }

  @override
  String youSaidPercentSure(int n) {
    return 'Je was $n% zeker';
  }

  @override
  String rungName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Dag één',
      'reading': 'Lezen',
      'answering': 'Antwoorden',
      'saying_how_sure': 'Zekerheid noemen',
      'calibrated': 'Gekalibreerd',
      'holding': 'Vasthouden',
      'sharp': 'Scherp',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String rungClaim(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Iedereen begint hier.',
      'reading': 'De gewoonte is begonnen.',
      'answering': 'Je legt je vast voor je de kaart omdraait.',
      'saying_how_sure': 'Je zet een getal op wat je denkt te weten.',
      'calibrated': 'Wat je zegt te weten, weet je.',
      'holding': 'Het blijft weken later nog bij je.',
      'sharp': 'Zeker als het moet, en goed als je het bent.',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String stepRead(int n) {
    return 'nog $n kaarten lezen';
  }

  @override
  String stepAnswer(int n) {
    return 'nog $n kaarten beantwoorden';
  }

  @override
  String stepJudge(int n) {
    return 'nog $n antwoorden met hoe zeker je bent';
  }

  @override
  String stepHold(int n) {
    return 'nog $n kaarten vasthouden';
  }

  @override
  String stepGap(int gap, int target) {
    return 'je zekerheid zit er $gap punten naast — $target is genoeg';
  }

  @override
  String stepBeforeJudged(int n) {
    return 'nog $n antwoorden voor de app je zekerheid beoordeelt';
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
      'curiosity': 'Nieuwsgierigheid',
      'observation': 'Oplettendheid',
      'method': 'Methode',
      'judgement': 'Oordeel',
      'insight': 'Inzicht',
      'discernment': 'Helderheid',
      'acumen': 'Scherpzinnigheid',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get levelUpTitle => 'Nieuw niveau';

  @override
  String levelUpGain(String skill, String n) {
    return 'Je grootste groei deze week: $skill, $n';
  }

  @override
  String levelUpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n antwoorden tot nu toe.',
      one: 'Eén antwoord tot nu toe.',
    );
    return '$_temp0';
  }

  @override
  String get levelLabel => 'Niveau';

  @override
  String levelPointsTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n punten tot $level',
      one: 'Nog 1 punt tot $level',
    );
    return '$_temp0';
  }

  @override
  String levelAnswersTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n antwoorden tot $level',
      one: 'Nog 1 antwoord tot $level',
    );
    return '$_temp0';
  }

  @override
  String get levelTop => 'Het hoogste niveau';

  @override
  String get levelShareTitle => 'Deel je niveau';

  @override
  String get signOutQuestion => 'Uitloggen?';

  @override
  String get signOutBody =>
      'Je reeks, bewaarde kaarten en staat van dienst blijven in je account. Dit wist ze van dit apparaat.';

  @override
  String get deleteAccount => 'Account verwijderen';

  @override
  String get deletingAccount => 'Je account wordt verwijderd…';

  @override
  String get deleteAccountQuestion => 'Je account verwijderen?';

  @override
  String deleteAccountBody(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'een abonnement beheer je in de App Store-instellingen.',
      'google': 'een abonnement beheer je in Google Play, onder Betalingen en abonnementen.',
      'other':
          'een abonnement beheer je in de winkel waar je het hebt gekocht.',
    });
    return 'Je account en de back-up ervan worden definitief verwijderd, en dit apparaat begint weer bij het begin. Astute+ wordt hiermee niet opgezegd: $_temp0';
  }

  @override
  String get deleteAccountConfirm => 'Definitief verwijderen';

  @override
  String get accountDeleted => 'Je account is verwijderd.';

  @override
  String get couldNotDeleteAccount =>
      'Het account kon niet worden verwijderd. Probeer het zo nog eens.';

  @override
  String get signOut => 'Uitloggen';

  @override
  String get signedInRecordOnAccount =>
      'Ingelogd. Je reeks en staat van dienst staan nu in je account.';

  @override
  String couldNotSignInWith(String label) {
    return 'Inloggen met $label is niet gelukt.';
  }

  @override
  String get signInNotAvailableBuild =>
      'Inloggen is in deze versie niet beschikbaar.';

  @override
  String get startOverQuestion => 'Opnieuw beginnen?';

  @override
  String get startOverBody =>
      'Wist alles op dit apparaat — reeks, bewaarde kaarten, antwoorden, je oordeelsgeschiedenis, vakken en abonnement — en opent de introductie opnieuw.';

  @override
  String get wipeIt => 'Wissen';

  @override
  String get yourRecord => 'Je staat van dienst';

  @override
  String get profileTodayFive => 'De vijf van vandaag';

  @override
  String profileTodayOf(int read, int of) {
    return '$read van $of';
  }

  @override
  String profileTodayToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n te lezen',
      one: '1 te lezen',
    );
    return '$_temp0';
  }

  @override
  String get profileJourneyScores => 'Al je scores, week na week';

  @override
  String profileInARowLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dagen op rij',
      one: 'dag op rij',
    );
    return '$_temp0';
  }

  @override
  String get profileWeekTitle => 'Laatste 7 dagen';

  @override
  String profileWeekPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'punten',
      one: 'punt',
    );
    return '$_temp0';
  }

  @override
  String get appearance => 'Uiterlijk';

  @override
  String get themeLight => 'Licht';

  @override
  String get themeDark => 'Donker';

  @override
  String get themeSystem => 'Systeem';

  @override
  String get yourTopics => 'Je vakken';

  @override
  String get edit => 'Bewerken';

  @override
  String get howWellYouKnowYourself => 'Hoe goed je jezelf kent';

  @override
  String get journeyButtonLine =>
      'Je niveau, de zetten die je blijft missen, je week in vragen';

  @override
  String get isTheGapClosing => 'Sluit het gat?';

  @override
  String get movesYouKeepMissing => 'De zetten die je blijft missen';

  @override
  String get dailyNudge => 'Dagelijks duwtje';

  @override
  String everyDayAt(String time) {
    return 'Elke dag om $time';
  }

  @override
  String get yourFivePillsBeforeCoffee =>
      'Je 5 kaarten, voor de eerste koffie.';

  @override
  String get browserOnlySpeaksOpen =>
      'Een browser spreekt alleen zolang hij open is, dus hiervoor is de telefoonversie nodig.';

  @override
  String get nudgeOff => 'Duwtje uit.';

  @override
  String nudgeOnEveryDayAt(String time) {
    return 'Duwtje aan, elke dag om $time.';
  }

  @override
  String get nudgeOnSystemSaidNo =>
      'Duwtje aan, maar het systeem zei nee. Zet meldingen voor Astute aan in de instellingen.';

  @override
  String get nudgeOnNeedsPhone =>
      'Duwtje aan. Bezorging heeft de telefoonversie nodig.';

  @override
  String savedN(int n) {
    return 'Bewaard · $n';
  }

  @override
  String get yourCards => 'Je kaarten';

  @override
  String get emptyLikedHint => 'Houd een kaart vast die je goed vindt';

  @override
  String get emptySavedHint => 'Tik op de bladwijzer van een kaart';

  @override
  String get lastSevenDays => 'Laatste 7 dagen';

  @override
  String get accountSection => 'Account';

  @override
  String get aboutSection => 'Over';

  @override
  String get manageSubscription => 'Abonnement beheren';

  @override
  String get howPillsAreWritten => 'Hoe we de kaarten schrijven';

  @override
  String get howTitle => 'Elke kaart hier is geschreven door een AI-model.';

  @override
  String get howIntro =>
      'We zeggen het liever meteen dan dat je het zelf ontdekt. Zo komt een kaart bij jou.';

  @override
  String get howStep1Title => 'Met AI geschreven';

  @override
  String get howStep1Line =>
      'Elke kaart volgt één opdracht: een vraag die het stellen waard is, een antwoord dat zegt waarom, en één zet die je opnieuw kunt gebruiken.';

  @override
  String get howStep2Title => 'Met bronnen, dan gelezen door een criticus';

  @override
  String get howStep2Line =>
      'Elke kaart zegt waar de feiten vandaan komen, en drie op de vier leiden met één tik naar het origineel, zodat je het zelf kunt controleren. De meeste worden gelezen door een tweede model dat als criticus optreedt, en wat het niet kan bevestigen komt op een lijst die een mens nakijkt. Die lijst is nog niet leeg.';

  @override
  String get howStep3Title => 'Vijf, elke ochtend gedeeld';

  @override
  String get howStep3Line =>
      'Uit de vakken die je koos, kaarten die je nog niet gelezen hebt. Een die je goed had, komt later terug, om te zien of hij is blijven hangen.';

  @override
  String get howStep4Title => 'Eerlijk gehouden door lezers';

  @override
  String get howStep4Line =>
      'Als genoeg lezers zeggen dat een kaart niet klopt, wordt ze niet meer gedeeld tot een mens haar heeft gecontroleerd.';

  @override
  String get howReportTitle => 'Iets fout gevonden?';

  @override
  String get howReportLine =>
      'Tik op het vlaggetje naast de bron van een kaart om haar te melden.';

  @override
  String get howFoot =>
      'We lezen elke melding, en we verbeteren een kaart liever dan dat we haar verdedigen.';

  @override
  String get howCoverCredit =>
      'Boekomslagen via Open Library, © de betreffende uitgevers.';

  @override
  String get signingIn => 'Inloggen…';

  @override
  String get signInWithApple => 'Inloggen met Apple';

  @override
  String get signInWithGoogle => 'Inloggen met Google';

  @override
  String acrossNAnswersHowSure(int n) {
    return 'Bij $n antwoorden zei je hoe zeker je was. Dit is wat er gebeurde.';
  }

  @override
  String get perfectlyCalibratedLine =>
      'Iemand die perfect gekalibreerd is, heeft 70% van de tijd gelijk als hij 70% zegt.';

  @override
  String get notEnoughAnswersYet => 'Nog niet genoeg antwoorden';

  @override
  String get confidenceMatchesAccuracy =>
      'Je zekerheid klopt met je trefzekerheid';

  @override
  String overconfidentBy(int points) {
    return 'Je bent $points punten te zeker';
  }

  @override
  String underconfidentBy(int points) {
    return 'Je bent $points punten te onzeker';
  }

  @override
  String saidPercent(int n) {
    return 'Gezegd $n%';
  }

  @override
  String rightPercentOf(int pct, int right, int count) {
    return 'goed $pct% ($right van $count)';
  }

  @override
  String moreOfThisToCome(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'nog $n contexten hiervan komen',
      one: 'nog 1 context hiervan komt',
    );
    return '$_temp0';
  }

  @override
  String get seeEveryPrincipleWithPlus => 'Zie elk principe met Astute plus';

  @override
  String moreBeingTracked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'nog $n worden gevolgd',
      one: 'nog 1 wordt gevolgd',
    );
    return '$_temp0';
  }

  @override
  String get shareMyRecord => 'Mijn staat van dienst delen';

  @override
  String lastCallsAgainstFirst(int n) {
    return 'Je laatste $n oordelen, tegen je eerste $n';
  }

  @override
  String closedByPoints(int n) {
    return '$n punten gesloten';
  }

  @override
  String openedByPoints(int n) {
    return '$n punten geopend';
  }

  @override
  String get holdingSteady => 'Blijft gelijk';

  @override
  String get measurementRunningPlus =>
      'De meting loopt. Astute+ laat je zien welke kant het op gaat.';

  @override
  String firstN(int n) {
    return 'Eerste $n';
  }

  @override
  String lastN(int n) {
    return 'Laatste $n';
  }

  @override
  String get trackingMoreClosely =>
      'Je zekerheid volgt je trefzekerheid dichter dan eerst.';

  @override
  String get distanceHasGrown =>
      'De afstand is gegroeid. De moeite waard om te vertragen voor je je vastlegt.';

  @override
  String get noRealMovementYet =>
      'Nog geen echte beweging. Dit duurt weken, geen dagen.';

  @override
  String get seeWhichWay => 'ZIE WELKE KANT';

  @override
  String get spotOn => 'precies goed';

  @override
  String pointsOver(int n) {
    return '$n te veel';
  }

  @override
  String pointsUnder(int n) {
    return '$n te weinig';
  }

  @override
  String get plusNameCaps => 'ASTUTE+';

  @override
  String trialDaysFree(int days) {
    return '$days dagen gratis';
  }

  @override
  String get seeThePlans => 'Bekijk de abonnementen';

  @override
  String get recordStartsToday => 'Je staat van dienst begint vandaag.';

  @override
  String dayWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dagen',
      one: 'dag',
    );
    return '$_temp0';
  }

  @override
  String pillReadWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'kaarten gelezen',
      one: 'kaart gelezen',
    );
    return '$_temp0';
  }

  @override
  String nPillsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten gelezen',
      one: '1 kaart gelezen',
    );
    return '$_temp0';
  }

  @override
  String nWeeksKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weken gehaald',
      one: '1 week gehaald',
    );
    return '$_temp0';
  }

  @override
  String nComingBack(int n) {
    return '$n komen terug';
  }

  @override
  String nFreezesInHand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n freezes over',
      one: '1 freeze over',
    );
    return '$_temp0';
  }

  @override
  String get freePlan => 'Gratis abonnement';

  @override
  String get welcomeBack => 'Welkom terug';

  @override
  String get comebackTitle => 'Fijn je weer te zien.';

  @override
  String get comebackStillYours => 'Nog steeds van jou';

  @override
  String bestStreakStillRecord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dagen zijn',
      one: 'Eén dag is',
    );
    return '$_temp0 nog steeds je record. Lees de vijf van vandaag en de teller begint weer bij één.';
  }

  @override
  String stillMostKeptTopic(String topic) {
    return '$topic is nog steeds het vak dat je het meest bewaart';
  }

  @override
  String cardsDueBackToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten die je goed had komen vandaag terug',
      one: '1 kaart die je goed had komt vandaag terug',
    );
    return '$_temp0';
  }

  @override
  String get startAgainWithTodaysFive =>
      'Opnieuw beginnen met de vijf van vandaag';

  @override
  String moveMyReminderTo(String time) {
    return 'Mijn herinnering naar $time verzetten';
  }

  @override
  String dailyNudgeMovedTo(String time) {
    return 'Dagelijks duwtje verzet naar $time.';
  }

  @override
  String get reminderAskTitle => 'Hoe laat wil je een herinnering?';

  @override
  String get reminderAskLine =>
      'Eén melding per dag, met een vraag uit je kaarten.';

  @override
  String get reminderAskTrialLine =>
      'We laten het je twee dagen voor het einde van je proefperiode weten.';

  @override
  String get reminderAskMorning => 'Ochtend';

  @override
  String get reminderAskLunch => 'Lunchtijd';

  @override
  String get reminderAskEvening => 'Avond';

  @override
  String get reminderAskOther => 'Ander tijdstip';

  @override
  String get reminderAskPick => 'Jij kiest';

  @override
  String get reminderAskUsual => 'Wanneer je meestal leest';

  @override
  String get reminderAskYes => 'Herinner me';

  @override
  String get reminderAskNotNow => 'Niet nu';

  @override
  String get placeAskTitle => 'Kaarten over waar je woont';

  @override
  String get placeAskLine =>
      'Af en toe geeft Astute je een kaart over de plek waar je woont — de geschiedenis, de wetenschap, de verrassingen.';

  @override
  String get placeOnlyCity =>
      'Alleen je stad wordt bewaard, nooit je precieze locatie.';

  @override
  String get placeAskPreviewLine => 'Bij jou in de buurt · Modena';

  @override
  String get placeAskPreviewQuestion => 'De Ghirlandina helt over. Hoeveel?';

  @override
  String get placeAskYes => 'Gebruik mijn locatie';

  @override
  String get placeAskNotNow => 'Niet nu';

  @override
  String get placeRowTitle => 'Waar je woont';

  @override
  String get placeRowOff => 'Uit';

  @override
  String get placeRowOffLine =>
      'Zet het aan voor kaarten over de plek waar je woont.';

  @override
  String get placeSwitchOn => 'Aanzetten';

  @override
  String get placeUseNow => 'Gebruik nu mijn locatie';

  @override
  String get placeRemove => 'Verwijderen';

  @override
  String placeSetTo(String place) {
    return 'Waar je woont: $place';
  }

  @override
  String get placeRemoved =>
      'Verwijderd. Astute bewaart niet meer waar je woont.';

  @override
  String get placeNotFound =>
      'Het lukte nu niet om te zien waar je bent. Astute probeert het een andere dag opnieuw.';

  @override
  String get placeDeniedNote =>
      'Geen probleem. Je kunt het altijd aanzetten in Profiel.';

  @override
  String get placeServicesOff =>
      'Locatie staat uit op deze telefoon. Zet het aan in de instellingen en probeer het opnieuw.';

  @override
  String get placeNotHere => 'Dit apparaat kan niet zeggen waar je bent.';

  @override
  String get notifSettingsTitle => 'Meldingen staan uit voor Astute';

  @override
  String get notifSettingsBody =>
      'Je telefoon vraagt het maar één keer. Sta meldingen toe in de instellingen en je vijf komen elke dag.';

  @override
  String get placeSettingsTitle => 'Locatie staat uit voor Astute';

  @override
  String get placeSettingsBody =>
      'Sta Astute in de instellingen toe je locatie te gebruiken, voor kaarten over de plek waar je woont. Alleen je stad wordt bewaard.';

  @override
  String get placeSettingsOpen => 'Open instellingen';

  @override
  String trialWarningTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Je Astute+-proefperiode eindigt over $days dagen.',
      one: 'Je Astute+-proefperiode eindigt morgen.',
      zero: 'Je Astute+-proefperiode eindigt vandaag.',
    );
    return '$_temp0';
  }

  @override
  String trialWarningBody(String date, String price, String path) {
    return 'Op $date begint je jaarabonnement voor $price. Wil je doorgaan, dan hoef je niets te doen. Opzeggen kan via $path.';
  }

  @override
  String trialEndsNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Je proefperiode eindigt over $days dagen',
      one: 'Je proefperiode eindigt morgen',
      zero: 'Je proefperiode eindigt vandaag',
    );
    return '$_temp0';
  }

  @override
  String get trialNoticeManage => 'Beheren';

  @override
  String subjectsInTheMix(int n, int total) {
    return '$n van $total vakken in de mix';
  }

  @override
  String get mixLeaveOut => 'Weglaten';

  @override
  String get mixPutBack => 'Terugzetten';

  @override
  String get lovesTitle => 'Kies de drie waar je van houdt';

  @override
  String get lovesLine => 'Je kunt ze altijd wijzigen in Profiel.';

  @override
  String lovesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n van 3',
      zero: 'Tik er tot drie aan',
    );
    return '$_temp0';
  }

  @override
  String get skipsTitle => 'Liever iets overslaan?';

  @override
  String skipsFull(int n) {
    return 'Hooguit $n: tik er een aan om hem terug te zetten.';
  }

  @override
  String get lovesFull => 'Hooguit drie: tik er een aan om het los te laten.';

  @override
  String get lovesProfileTitle => 'Vakken waar je van houdt';

  @override
  String get lovesProfileNone =>
      'Nog geen. Kies er tot drie, dan komen ze vaker langs.';

  @override
  String get lovesEditLine => 'Hooguit drie. Ze komen vaker langs in je vijf.';

  @override
  String get next => 'Volgende';

  @override
  String get whatShouldWeTalkAbout => 'Waar zullen we het over hebben?';

  @override
  String get fivePillsADayPick =>
      'Vijf kaarten per dag, elke ochtend nieuwe. Kies de vakken die je in de mix wilt — je kunt ze later veranderen.';

  @override
  String startWithNTopics(int n) {
    return 'Beginnen met $n vakken';
  }

  @override
  String saveNTopics(int n) {
    return '$n vakken opslaan';
  }

  @override
  String pickAtLeastN(int n) {
    return 'Kies er minstens $n';
  }

  @override
  String get swipeToSeeMore => 'Veeg voor meer';

  @override
  String get introFiveTitle => 'Vijf kaarten per dag';

  @override
  String get introFiveLine =>
      'Antwoord, zeg hoe zeker je bent, en zie of je gelijk had.';

  @override
  String get introSureTitle => 'Zeg hoe zeker je bent';

  @override
  String get introSureLine =>
      'Astute laat zien hoe vaak je gelijk hebt als je zo zeker bent.';

  @override
  String get introSourceTitle => 'Elke kaart noemt haar bron';

  @override
  String get introSourceLine =>
      'De kaarten zijn met AI geschreven. Zo controleren we ze.';

  @override
  String get tagline =>
      'Begrijp het waarom van dingen en hoe ver je op je kennis kunt vertrouwen';

  @override
  String get continueWithApple => 'Doorgaan met Apple';

  @override
  String get continueWithGoogle => 'Doorgaan met Google';

  @override
  String get startReading => 'Beginnen';

  @override
  String get haveAnAccount => 'Heb je al een account?';

  @override
  String get signInLink => 'Inloggen';

  @override
  String get signInWelcomeTitle => 'Welkom terug';

  @override
  String get signInWelcomeLine =>
      'Log in, en je reeks, je bewaarde kaarten en je staat van dienst komen met je mee terug.';

  @override
  String get keepStreakOnNewPhone =>
      'Neem je reeks mee naar een nieuwe telefoon';

  @override
  String get keepStreakTitle => 'Houd je reeks vast';

  @override
  String get keepStreakLine =>
      'Log in, en een nieuwe telefoon gaat verder waar deze ophoudt: je reeks, je bewaarde kaarten, je staat van dienst.';

  @override
  String get signInNotNow => 'Niet nu';

  @override
  String subjectName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'thinking': 'Denken',
      'science': 'Wetenschap',
      'maths': 'Wiskunde',
      'space': 'Ruimte',
      'psychology': 'Psychologie',
      'economics': 'Economie',
      'technology': 'Technologie',
      'history': 'Geschiedenis',
      'human_body': 'Lichaam',
      'philosophy': 'Filosofie',
      'pop_culture': 'Popcultuur',
      'nature': 'Natuur',
      'language': 'Taal',
      'weird_facts': 'Rariteiten',
      'sport': 'Sport',
      'cinema': 'Film',
      'music': 'Muziek',
      'art': 'Kunst',
      'medicine': 'Geneeskunde',
      'food': 'Eten',
      'life': 'Leven',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get cardsInEnglishNote =>
      'De kaarten zijn voorlopig in het Engels; de app spreekt jouw taal.';

  @override
  String termsLine(String terms, String privacy) {
    return 'Door verder te gaan ga je akkoord met onze $terms en $privacy';
  }

  @override
  String get termsLineTerms => 'Gebruiksvoorwaarden';

  @override
  String get termsLinePrivacy => 'Privacyverklaring';

  @override
  String get skip => 'Overslaan';

  @override
  String get barMoveCaps => 'OM TE ONTHOUDEN';

  @override
  String get widgetFootPlain => 'Vijf kaarten, twee minuten.';

  @override
  String widgetFootStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dagen op rij',
      one: '1 dag op rij',
    );
    return '$_temp0';
  }

  @override
  String get widgetFootDone => 'Klaar voor vandaag';

  @override
  String get widgetStreakStart =>
      'Lees de vijf van vandaag om een reeks te starten.';

  @override
  String get widgetFiveTitle => 'De vijf van vandaag';

  @override
  String widgetFiveRead(int n) {
    return '$n van 5 gelezen';
  }

  @override
  String get widgetFiveDone => 'Alle vijf gelezen';

  @override
  String get widgetFiveWaiting => 'Er wachten vijf nieuwe kaarten';

  @override
  String get widgetShelfTitle => 'Ontdek';

  @override
  String get widgetShelfFrom => 'Uit Ontdek';

  @override
  String get dayStreakCaps => 'DAGEN OP RIJ';

  @override
  String sourceLabel(String source) {
    return 'Bron · $source';
  }

  @override
  String sourceLabelKind(String kind, String source) {
    return '$kind · $source';
  }

  @override
  String deeperFootLabel(String source) {
    return 'Verdiepen. Bron: $source';
  }

  @override
  String get sourceKindPaper => 'Studie';

  @override
  String get sourceKindBook => 'Boek';

  @override
  String get sourceKindInstitution => 'Instelling';

  @override
  String get sourceKindDocument => 'Document';

  @override
  String get sourceKindData => 'Cijfers';

  @override
  String get sourceKindReference => 'Naslagwerk';

  @override
  String get sourceKindNews => 'Krant';

  @override
  String get sourceKindCompany => 'Bedrijfsbron';

  @override
  String get sourceKindStandard => 'Norm';

  @override
  String get sourceKindArithmetic => 'Berekening';

  @override
  String get plusIsActive => 'ASTUTE+ IS ACTIEF';

  @override
  String tryFreeThen(int days, String price, String suffix) {
    return '$days dagen gratis, daarna $price$suffix';
  }

  @override
  String subscribeFor(String price, String suffix) {
    return 'Abonneer voor $price$suffix';
  }

  @override
  String get paywallRecordTitle => 'Ontdek hoeveel je echt weet.';

  @override
  String get paywallRecordMark => 'echt';

  @override
  String get paywallRecordLine =>
      'Hoe zeker je bent tegen hoe vaak je gelijk hebt, week na week.';

  @override
  String paywallRecordOver(int sure, int right) {
    return 'Je zegt $sure% zeker. Je hebt $right% gelijk. Astute+ laat zien of het gat kleiner wordt.';
  }

  @override
  String paywallRecordUnder(int sure, int right) {
    return 'Je zegt $sure% zeker. Je hebt $right% gelijk: je weet meer dan je denkt.';
  }

  @override
  String paywallRecordEven(int sure, int right) {
    return 'Je zegt $sure% zeker. Je hebt $right% gelijk: bijna gelijk. Astute+ laat zien of dat zo blijft.';
  }

  @override
  String get paywallOutcomeTitle => 'Laat je door niemand beetnemen.';

  @override
  String get paywallOutcomeMark => 'beetnemen.';

  @override
  String get paywallOutcomeLine =>
      'Vijf voor jou gekozen. Wat je mist, komt terug.';

  @override
  String get paywallFiveTitle => 'Alle vijf, van jou.';

  @override
  String get paywallFiveMark => 'van jou.';

  @override
  String get paywallReadTitle => 'Wat je gelezen hebt, dag na dag.';

  @override
  String get paywallReadMark => 'dag na dag.';

  @override
  String get paywallReadLine =>
      'Gratis de laatste zeven dagen. Met Astute+ allemaal.';

  @override
  String get perkGapTitle => 'Het gat, week na week';

  @override
  String get perkGapLine =>
      'Je reis, week na week: hoe zeker tegenover hoe goed, en de zetten die je blijft missen.';

  @override
  String get perkOwnFiveTitle => 'Alle vijf voor jou gekozen';

  @override
  String get perkOwnFiveLine =>
      'Elke dag, op jouw niveau, en wat je mist komt terug.';

  @override
  String get perkReadTitle => 'Elke dag die je gelezen hebt';

  @override
  String get perkReadLine =>
      'Je laatste dagen, elk met zijn vijf kaarten, klaar om weer te openen.';

  @override
  String get perkAskTitle => 'AI legt elke kaart uit, in het Nederlands';

  @override
  String get perkAskLine => 'Daarna test ze je met een nieuw geval.';

  @override
  String get perkCoachTitle => 'Een notitie over jou, elke week';

  @override
  String get perkCoachLine =>
      'Jij vraagt, de AI schrijft: waar je misgaat, wat je oefent.';

  @override
  String get threeTitle => 'De drie van vandaag';

  @override
  String threeStep(int n, int total) {
    return '$n van $total';
  }

  @override
  String get threeSame =>
      'Vandaag voor iedereen dezelfde drie. Ongeveer een minuut.';

  @override
  String threeYouSaid(String guess) {
    return 'Jij zei $guess.';
  }

  @override
  String threePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n punten',
      one: '+1 punt',
      zero: 'Geen punten',
    );
    return '$_temp0';
  }

  @override
  String get threeNext => 'Volgende';

  @override
  String get threeSeeScore => 'Bekijk je score';

  @override
  String get threeDone => 'De drie van vandaag · klaar';

  @override
  String get threeYou => 'Jij';

  @override
  String whyMissing(String move) {
    return 'Een denkstap die je vaak mist: $move';
  }

  @override
  String whyMoveAgain(String move) {
    return '$move, terug in een nieuw geval';
  }

  @override
  String get whyAgain => 'Terug voor een tweede blik';

  @override
  String whyGoal(String goal) {
    return 'Voor je doel: $goal';
  }

  @override
  String whyLiked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Zoals $n kaarten die je leuk vond',
      one: 'Zoals een kaart die je leuk vond',
    );
    return '$_temp0';
  }

  @override
  String whyHard(String subject) {
    return 'Een moeilijke: in $subject ben je sterk';
  }

  @override
  String whyLevel(String subject) {
    return 'Op jouw niveau in $subject';
  }

  @override
  String whyGentle(String subject) {
    return 'Een makkelijke ingang tot $subject';
  }

  @override
  String whyYourSubject(String subject) {
    return 'Uit $subject, een van je vakken';
  }

  @override
  String get whyRandom => 'Willekeurig gekozen uit je vakken';

  @override
  String get whyTitle => 'Waarom deze kaart';

  @override
  String whyTrains(String move) {
    return 'Ze traint: $move';
  }

  @override
  String whyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n keer tegengekomen.',
      one: 'Eén keer tegengekomen.',
    );
    return '$_temp0';
  }

  @override
  String whyRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n keer goed.',
      one: 'Eén keer goed.',
      zero: 'Nog nooit goed.',
    );
    return '$_temp0';
  }

  @override
  String whyLevelRow(String subject) {
    return 'Jouw niveau in $subject';
  }

  @override
  String whyLevelWord(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'starting': 'Net begonnen',
      'some': 'Op weg',
      'strong': 'Sterk',
      'other': 'Op weg',
    });
    return '$_temp0';
  }

  @override
  String get whyLastMetRow => 'Laatst met deze denkstap';

  @override
  String whyDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dagen geleden',
      one: 'Gisteren',
      zero: 'Vandaag',
    );
    return '$_temp0';
  }

  @override
  String get whyGoalRow => 'Je doel';

  @override
  String get whyLikedRow => 'Vergelijkbare kaarten die je leuk vond';

  @override
  String get whyRandomLine =>
      'Bij het gratis abonnement wordt een deel van elke dag willekeurig gekozen uit de vakken die je hield.';

  @override
  String get whyPlusLine =>
      'Met Astute+ worden alle vijf voor jou gekozen: op jouw niveau, naar je smaak, en de denkstappen die je mist komen terug.';

  @override
  String get whyMakeMine => 'Alle vijf voor mij';

  @override
  String get whyMore => 'Meer zoals deze';

  @override
  String get whyMoreDone => 'Genoteerd: meer zoals deze';

  @override
  String get whyLess => 'Minder';

  @override
  String get whyTune => 'Je mix afstellen';

  @override
  String get searchTry => 'Probeer';

  @override
  String get searchByNeed => 'Naar behoefte';

  @override
  String get searchByKind => 'Naar soort';

  @override
  String kindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'play': 'Om te spelen',
      'quiz': 'Quizzen',
      'estimate': 'Schattingen',
      'debate': 'Debatten',
      'quick': 'Snel gelezen',
      'other': 'Kaarten',
    });
    return '$_temp0';
  }

  @override
  String kindCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten',
      one: '1 kaart',
    );
    return '$_temp0';
  }

  @override
  String get areaUsefulFor => 'Handig voor';

  @override
  String areaPaths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cursussen · elk tien kaarten',
      one: 'Eén cursus · tien kaarten',
    );
    return '$_temp0';
  }

  @override
  String get areaMoves => 'De denkstappen die je hier traint';

  @override
  String get areaMoreCards => 'Meer kaarten hiervoor';

  @override
  String get pathKicker => 'Cursus';

  @override
  String pathMeta(String subject, int n, int minutes) {
    return '$subject · $n kaarten · zo\'n $minutes min';
  }

  @override
  String pathPartOf(int part, int parts) {
    return 'Niveau $part van $parts';
  }

  @override
  String pathTrains(String moves) {
    return 'Traint: $moves';
  }

  @override
  String pathReadOf(int n, int total) {
    return '$n van $total gelezen';
  }

  @override
  String get pathFreeTag => 'Gratis';

  @override
  String get pathStart => 'Begin de cursus';

  @override
  String pathContinueAt(int n) {
    return 'Verder · kaart $n';
  }

  @override
  String get pathContinue => 'Verder';

  @override
  String get notesTitle => 'Notities';

  @override
  String get noteYours => 'Jouw notitie';

  @override
  String get noteAdd => 'Notitie toevoegen';

  @override
  String get noteEdit => 'Bewerken';

  @override
  String get noteSave => 'Opslaan';

  @override
  String get noteDelete => 'Notitie verwijderen';

  @override
  String get noteHint => 'Wat wil je onthouden van deze kaart?';

  @override
  String get notesEmpty =>
      'Nog geen notities. Open een kaart die je hebt bewaard en schrijf op wat je wilt onthouden.';

  @override
  String get pathUnlock => 'Alle cursussen ontgrendelen';

  @override
  String get pathFreeLine =>
      'De eerste twee kaarten van elke cursus zijn gratis.';

  @override
  String pathNextPart(int n) {
    return 'Niveau $n: dieper';
  }

  @override
  String pathDeeperLine(int n) {
    return 'Nog $n kaarten over hetzelfde thema, moeilijker.';
  }

  @override
  String get pathAgain => 'Opnieuw lezen';

  @override
  String get subjectKicker => 'Vak';

  @override
  String subjectReadOf(int n, int total) {
    return '$n van $total kaarten gelezen';
  }

  @override
  String subjectRight(int right, int answered) {
    return '$right goed van $answered beantwoord';
  }

  @override
  String subjectToNext(int n, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n goede antwoorden tot niveau $level',
      one: 'Eén goed antwoord tot niveau $level',
    );
    return '$_temp0';
  }

  @override
  String get subjectLevel => 'Niveau';

  @override
  String subjectInside(String subject) {
    return 'Binnen $subject';
  }

  @override
  String get journeySubjectsTap => 'Tik op een vak voor zijn eigen pagina.';

  @override
  String moveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Basiskansen',
      'survivorship': 'Overlevers',
      'regression': 'Terug naar het gemiddelde',
      'confirmation': 'Bevestiging',
      'anchoring': 'Ankeren',
      'sampling': 'Steekproef',
      'confounding': 'Verstorende factoren',
      'counterfactual': 'Vergeleken met wat',
      'multipleComparisons': 'Veel pogingen',
      'availability': 'Beschikbaarheid',
      'sunkCost': 'Verzonken kosten',
      'conjunction': 'Conjunctie',
      'conditional': 'Voorwaardelijke kans',
      'independence': 'Onafhankelijkheid',
      'coincidence': 'Toeval',
      'exponential': 'Exponentiële groei',
      'reflection': 'Het snelle antwoord',
      'simpson': 'Totalen',
      'estimation': 'Schatten',
      'computation': 'Uitrekenen',
      'other': 'Redeneren',
    });
    return '$_temp0';
  }

  @override
  String moveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Hoe nauwkeurig een test is, zegt niet hoe waarschijnlijk het voor jou is',
      'survivorship': 'De data die je hebt, zijn de data die overleefden',
      'regression': 'Uitschieters zakken vanzelf terug',
      'confirmation': 'Zoeken naar een ja is geen test',
      'anchoring': 'Het eerste getal dat valt, verschuift alle getallen erna',
      'sampling': 'Wie in de steekproef zit, bepaalt wat die kan zeggen',
      'confounding': 'Misschien veroorzaakt iets anders allebei',
      'counterfactual': 'Een verandering zegt niets zonder vergelijking',
      'multipleComparisons': 'Test genoeg dingen en één slaagt',
      'availability': 'Makkelijk voor te stellen is niet hetzelfde als vaak',
      'sunkCost':
          'Uitgegeven is uitgegeven; alleen wat over is, valt te beslissen',
      'conjunction':
          'Details maken een verhaal geloofwaardiger en minder waarschijnlijk',
      'conditional': 'Wat je hoort, verandert de kansen',
      'independence': 'Toeval heeft geen geheugen',
      'coincidence': 'Zeldzame dingen zijn gewoon als er veel pogingen zijn',
      'exponential': 'Niemand heeft gevoel voor verdubbelen',
      'reflection':
          'Het antwoord dat eerst opkomt, is het antwoord om te checken',
      'simpson': 'Een geheel kan overhellen waar geen enkel deel overhelt',
      'estimation':
          'Breek het onbeantwoordbare op in dingen die je kunt schatten',
      'computation': 'Een probleem dat je echt kunt afmaken',
      'other': 'Redeneren',
    });
    return '$_temp0';
  }

  @override
  String get threeSend => 'Versturen';

  @override
  String get threeWhy => 'Bekijk het waarom';

  @override
  String threeYesterday(int score) {
    return 'De drie van gisteren: $score van 300.';
  }

  @override
  String get fiveTitle => 'De uitdaging van vandaag';

  @override
  String get fiveSame =>
      'Vandaag voor iedereen dezelfde vijf. Ongeveer twee minuten.';

  @override
  String get fiveDone => 'De uitdaging van vandaag · klaar';

  @override
  String dailyOf(int max) {
    return 'van $max';
  }

  @override
  String dailyPickRight(String answer) {
    return 'Goed: $answer';
  }

  @override
  String dailyPickWrong(String answer) {
    return 'Niet helemaal. Goed: $answer';
  }

  @override
  String dailyYourPick(String answer) {
    return 'Jouw antwoord: $answer';
  }

  @override
  String dailyBetter(int pct, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Beter dan $pct% van de $n spelers van vandaag.',
    );
    return '$_temp0';
  }

  @override
  String dailyPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tot nu toe $n spelers vandaag.',
      one: 'Tot nu toe 1 speler vandaag.',
    );
    return '$_temp0';
  }

  @override
  String dailyFirst(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Een van de eerste $n vandaag: nog te weinig om te vergelijken.',
      one: 'De eerste die vandaag speelt: nog te weinig om te vergelijken.',
    );
    return '$_temp0';
  }

  @override
  String get dailyCounting => 'De spelers van vandaag worden geteld…';

  @override
  String dailyAverage(int right, int total, String avg) {
    return 'Je had er $right van de $total goed. Bij deze hebben lezers er gemiddeld $avg goed.';
  }

  @override
  String get dailyUncounted =>
      'De spelers van vandaag kunnen nu niet worden geteld.';

  @override
  String get dailyEach => 'Vraag voor vraag';

  @override
  String dailyItemRight(int pct) {
    return '$pct% van de spelers van vandaag had het goed';
  }

  @override
  String dailyItemGuess(String guess) {
    return 'Gemiddelde schatting vandaag: $guess';
  }

  @override
  String get dailyItemFew => 'Nog te weinig antwoorden om te vergelijken';

  @override
  String fiveYesterday(int score) {
    return 'De vijf van gisteren: $score van 500.';
  }

  @override
  String fiveShareHead(String date) {
    return 'Astute · De uitdaging van vandaag · $date';
  }

  @override
  String fiveChallengeLine(int right) {
    return 'Ik had $right van de vijf van vandaag goed op Astute. Kun jij het beter?';
  }

  @override
  String get fiveChallengeAll =>
      'Ik had de vijf van vandaag op Astute allemaal goed. Kun jij dat ook?';

  @override
  String get fiveChallengeInvite =>
      'De uitdaging van vandaag op Astute. Hoeveel heb jij er goed?';

  @override
  String threeShareHeadIn(String subject, String date) {
    return 'Astute · De drie van vandaag · $subject · $date';
  }

  @override
  String dailyShareScore(int score, int max, int day) {
    return '$score van $max · dag $day';
  }

  @override
  String dailyShareScoreAlone(int score, int max) {
    return '$score van $max';
  }

  @override
  String get skillsTitle => 'Wat leren';

  @override
  String get skillsTitleMark => 'leren';

  @override
  String get skillsLine =>
      'Elk antwoord beweegt je score. Kaarten die trainen wat je kiest, dragen zijn teken.';

  @override
  String get skillsDone => 'Klaar';

  @override
  String get skillsFocus => 'IN FOCUS';

  @override
  String get skillMarkKicker => 'DEZE KAART TRAINT';

  @override
  String skillMarkLabel(String skill) {
    return 'Traint $skill';
  }

  @override
  String get skillMarkBody =>
      'Een van de vaardigheden waar je op focust. Elk antwoord op een kaart als deze beweegt je score daarin.';

  @override
  String get skillMarkOpen => 'Bekijk deze vaardigheid';

  @override
  String get trainingTitle => 'Jouw training';

  @override
  String get trainingLine =>
      'Elk antwoord beweegt je score, een moeilijke kaart goed het meest. Er is geen plafond.';

  @override
  String get trainingOthers => 'De andere';

  @override
  String get trainingEmpty =>
      'Kies waar je beter in wilt worden. Elk antwoord op een kaart die het traint, beweegt je score, en de kaart draagt zijn teken.';

  @override
  String get trainingPick => 'Vaardigheden kiezen';

  @override
  String trainingMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'en nog $n',
      one: 'en nog 1',
    );
    return '$_temp0';
  }

  @override
  String get aimTitle => 'Waar wil je scherper zijn?';

  @override
  String get aimLine =>
      'Kies er één. Elke dag zijn er kaarten voor, en je kunt het altijd wijzigen.';

  @override
  String aimWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Deze week $n kaarten hiervoor',
      one: 'Deze week 1 kaart hiervoor',
      zero: 'Deze week nog geen kaart hiervoor',
    );
    return '$_temp0';
  }

  @override
  String answersRightOf(int right, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right van $n goed',
      one: '1 van $n goed',
    );
    return '$_temp0';
  }

  @override
  String get aimOpen => 'Alles voor dit doel';

  @override
  String get aimPlus =>
      'Met Astute+: elke cursus hiervoor, en elke week een notitie over waar je misgaat.';

  @override
  String get aimNone =>
      'Kies waar je scherper wilt zijn: elke dag zijn er kaarten voor.';

  @override
  String get aimPick => 'Kies een doel';

  @override
  String get strengthsTitle => 'Waar je sterk bent';

  @override
  String get strengthsLine =>
      'Uit je antwoorden, niet gekozen: waar je het vaakst goed zit en waar je misgaat.';

  @override
  String strengthsFew(String skills) {
    return 'Nog te weinig antwoorden: $skills.';
  }

  @override
  String strengthsPractice(String skill) {
    return 'Oefen $skill';
  }

  @override
  String get strengthsBest => 'Je sterke punt';

  @override
  String get strengthsWeak => 'Waar je het vaakst misgaat';

  @override
  String get strengthsLocked =>
      'Waar je het vaakst misgaat, en de rest, met Astute+.';

  @override
  String get strengthsEmpty =>
      'Nog een paar antwoorden, dan zie je hier waar je sterk bent.';

  @override
  String get readTitle => 'Waar je al scherp bent';

  @override
  String get readBlind => 'Je blinde vlek';

  @override
  String get readLocked =>
      'Vijf kaarten over je blinde vlek, en je hele profiel, met Astute+.';

  @override
  String get readEmpty =>
      'Nog een paar antwoorden, dan zie je hier waar je scherp bent en waar niet.';

  @override
  String get readNoAim =>
      'Kies hierboven waar je scherper wilt zijn: je antwoorden laten zien waar je dat al bent.';

  @override
  String get readLine =>
      'De vaardigheden die dit doel vraagt, gelezen uit je antwoorden: waar je scherp bent, en je blinde vlek.';

  @override
  String get readOthers => 'De rest van je profiel';

  @override
  String get focusTitle => 'De focus van de week';

  @override
  String get focusFromGoal =>
      'Gekozen uit je doel: elke week een andere vaardigheid.';

  @override
  String get focusFromMisses =>
      'Gekozen uit je antwoorden: waar je het vaakst misgaat.';

  @override
  String get focusLine =>
      'Kaarten die hierop trainen dragen het teken. Op zondag: hoe de week ging.';

  @override
  String focusLast(String skill) {
    return 'Vorige week: $skill';
  }

  @override
  String focusNext(String skill) {
    return 'Vanaf maandag: $skill';
  }

  @override
  String get focusResult => 'Hoe de week ging';

  @override
  String get focusPlus =>
      'Met Astute+ kiezen je antwoorden de focus: waar je het vaakst misgaat.';

  @override
  String get focusMarkBody =>
      'Deze week train je deze vaardigheid: kaarten die haar trainen dragen dit teken. Op zondag zie je hoe het ging.';

  @override
  String focusShelf(String skill) {
    return 'Focus van de week: $skill';
  }

  @override
  String get focusShelfLine => 'Kaarten hiervoor, nog niet gelezen.';

  @override
  String get focusOpen => 'Jouw week';

  @override
  String get scoreTitle => 'Astute-score';

  @override
  String scoreWeek(String n) {
    return '$n deze week';
  }

  @override
  String get scoreStart => 'Je eerste antwoord zet hem in gang.';

  @override
  String scoreMoveLabel(String name, String n) {
    return '$name: $n voor dit antwoord';
  }

  @override
  String scoreAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'uit $n antwoorden',
      one: 'uit 1 antwoord',
    );
    return '$_temp0';
  }

  @override
  String get videoKicker => 'Video';

  @override
  String get videoPlay => 'Afspelen';

  @override
  String get videoPause => 'Pauzeren';

  @override
  String get videoWatchAgain => 'Opnieuw kijken';

  @override
  String get videoOffline =>
      'De video heeft een verbinding nodig. Tik om het opnieuw te proberen.';

  @override
  String get skillsRowTitle => 'Wat je wilt leren';

  @override
  String skillName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Kritisch denken',
      'decisions': 'Beter beslissen',
      'money': 'Geld en sparen',
      'numbers': 'Cijfers en statistiek',
      'talk': 'Communiceren',
      'persuade': 'Overtuigen',
      'people': 'Mensen begrijpen',
      'fakes': 'Nepnieuws herkennen',
      'science': 'Denken als wetenschapper',
      'focus': 'Focus',
      'lead': 'Leiderschap',
      'culture': 'Algemene kennis',
      'other': '$key',
    });
    return '$_temp0';
  }

  @override
  String skillLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Een goed argument onderscheiden van een misleidend.',
      'decisions': 'Kiezen met risico’s en kansen, niet op gevoel.',
      'money': 'Prijzen, rente, aanbiedingen: waar je geld heen gaat.',
      'numbers': 'Percentages en grafieken lezen zonder je te laten foppen.',
      'talk': 'Begrepen worden, in woord en geschrift.',
      'persuade': 'Overtuigen, en merken wanneer jij overtuigd wordt.',
      'people': 'Waarom mensen doen wat ze doen.',
      'fakes': 'Nepnieuws, bewerkte foto’s en opgeblazen studies herkennen.',
      'science': 'Een idee toetsen voordat je het gelooft.',
      'focus': 'Je aandacht langer houden waar het telt.',
      'lead': 'Een groep leiden en voor iedereen beslissen.',
      'culture': 'Geschiedenis, wetenschap, kunst: wat iedereen aanhaalt.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get perkFiveShort => 'Op jouw niveau, en wat je mist, komt terug.';

  @override
  String get perkShelvesTitle => 'Boeken in 15 minuten, en elke cursus';

  @override
  String get perkShelvesLine =>
      'Allemaal open. De boeken kun je ook beluisteren.';

  @override
  String get perkGapShort => 'Hoe zeker je bent tegen hoe vaak je gelijk hebt.';

  @override
  String get perkReadShort => 'Om weer te openen wanneer je wilt.';

  @override
  String get trialToday => 'Vandaag · heel Astute+, gratis';

  @override
  String trialReminder(int day) {
    return 'Dag $day · we herinneren je eraan';
  }

  @override
  String trialCharge(int day, String price, String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'year': 'per jaar',
      'other': 'per maand',
    });
    return 'Dag $day · $price $_temp0, automatisch verlengd tot je opzegt';
  }

  @override
  String chargedTodayRenews(String price, String suffix) {
    return '$price$suffix vandaag afgeschreven, automatisch verlengd tot je opzegt';
  }

  @override
  String renewsAfterFree(int days, String price, String suffix) {
    return '$days dagen gratis, daarna $price$suffix, automatisch verlengd tot je opzegt';
  }

  @override
  String cancelHow(String where) {
    return 'Zeg op wanneer je wilt via $where, uiterlijk 24 uur voor de verlenging.';
  }

  @override
  String get cancelWhereIos => 'Instellingen › je naam › Abonnementen';

  @override
  String get cancelWhereAndroid =>
      'Google Play › Betalingen en abonnementen › Abonnementen';

  @override
  String storeAsking(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Prijzen opvragen bij de App Store…',
      'other': 'Prijzen opvragen bij Google Play…',
    });
    return '$_temp0';
  }

  @override
  String storeUnreachable(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'De App Store is niet bereikbaar',
      'other': 'Google Play is niet bereikbaar',
    });
    return '$_temp0';
  }

  @override
  String get storeUnreachableLine =>
      'De prijzen en de gratis proefperiode komen uit de store. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get purchasePending =>
      'Wacht op goedkeuring. Astute+ gaat open zodra de betaling rond is.';

  @override
  String get oneMoment => 'Even geduld…';

  @override
  String get purchaseConfirming => 'Betaling wordt bevestigd…';

  @override
  String get purchaseConfirmingSlow =>
      'Dit duurt langer dan normaal. De betaling is veilig: Astute+ gaat vanzelf aan.';

  @override
  String get closeLabel => 'Sluiten';

  @override
  String get thatDidNotGoThrough => 'Dat is niet gelukt.';

  @override
  String get plusIsBack => 'Astute+ is terug.';

  @override
  String get nothingToRestore => 'Niets te herstellen op dit account.';

  @override
  String get planYearly => 'Jaarlijks';

  @override
  String get planMonthly => 'Maandelijks';

  @override
  String get perYearShort => '/jaar';

  @override
  String get perMonthShort => '/maand';

  @override
  String get perYear => 'per jaar';

  @override
  String aMonth(String price) {
    return '$price per maand';
  }

  @override
  String savePercent(int n) {
    return 'BESPAAR $n%';
  }

  @override
  String get perMonth => 'per maand';

  @override
  String get billedMonthly => 'maandelijks afgerekend';

  @override
  String get cancelTheTrial => 'Proefperiode stoppen';

  @override
  String get cancelAnyTime => 'Altijd opzegbaar';

  @override
  String get restorePurchases => 'Aankopen herstellen';

  @override
  String get termsOfUse => 'Voorwaarden';

  @override
  String get privacyPolicy => 'Privacy';

  @override
  String planPrice(String label, String price, String per) {
    return '$label, $price $per';
  }

  @override
  String get pickASideNoRightAnswer =>
      'Kies een kant. Er is geen goed antwoord.';

  @override
  String get estimateCloseEnough => 'Schat. Dichtbij telt.';

  @override
  String get tapToReveal => 'Tik om te onthullen';

  @override
  String get verdictRight => 'Goed.';

  @override
  String get verdictClose => 'Dichtbij genoeg.';

  @override
  String get verdictWrong => 'Niet helemaal.';

  @override
  String verdictSure(int pct) {
    return 'Je was $pct% zeker.';
  }

  @override
  String verdictYouSaid(String given) {
    return 'Je zei $given';
  }

  @override
  String verdictYouSaidSure(String given, int pct) {
    return 'Je zei $given, $pct% zeker';
  }

  @override
  String verdictRightIs(String answer) {
    return 'Goed: $answer';
  }

  @override
  String verdictRightWithin(String answer, String low, String high) {
    return 'Goed: $answer ($low tot $high telde)';
  }

  @override
  String get giveMeANudge => 'Geef me een hint';

  @override
  String get beingRightMattersLess =>
      'Gelijk hebben telt minder dan weten hoe vaak je het hebt.';

  @override
  String get writeItBeforeTheirs => 'Schrijf het op voor je het hunne leest.';

  @override
  String get youAnsweredThisOne => 'Deze heb je al beantwoord.';

  @override
  String get reviewGotIt => 'Goed';

  @override
  String get reviewNotThisTime => 'Deze keer niet';

  @override
  String get reviewSkipped => 'Deze heb je overgeslagen';

  @override
  String get reviewYourSide => 'Jouw kant';

  @override
  String get reviewYourAnswer => 'Jouw antwoord';

  @override
  String get reviewTapForWhy => 'Tik op een antwoord om te zien waarom.';

  @override
  String reviewYouSaid(String answer) {
    return 'Jouw antwoord: $answer';
  }

  @override
  String difficultyLabel(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'easy': 'Makkelijk',
      'medium': 'Gemiddeld',
      'hard': 'Moeilijk',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String commitBeforeYouTurn(String difficulty) {
    return '$difficulty · leg je vast voor je hem omdraait.';
  }

  @override
  String get yourAnswer => 'Je antwoord';

  @override
  String get checkMyAnswer => 'Mijn antwoord checken';

  @override
  String get howSureAreYou => 'Hoe zeker ben je?';

  @override
  String percentSure(int n) {
    return '$n procent zeker';
  }

  @override
  String get inOneLineWhy => 'In één zin — waarom?';

  @override
  String get because => 'Omdat…';

  @override
  String get nowShowMeTheOtherSide => 'Laat me nu de andere kant zien';

  @override
  String get skipShowMeAnyway => 'Overslaan — toch laten zien';

  @override
  String get youTookCaps => 'JIJ KOOS';

  @override
  String get putSimplyCaps => 'SIMPEL GEZEGD';

  @override
  String get explainLikeImThree => 'Leg het uit als aan een kind';

  @override
  String get whatTheOtherSideSaysCaps => 'WAT DE ANDERE KANT ZEGT';

  @override
  String get whatTheOtherSideSays => 'Wat de andere kant zegt';

  @override
  String theTrap(String trap) {
    return 'De valkuil: $trap';
  }

  @override
  String youTookTheSide(String side) {
    return 'Je koos de kant: $side';
  }

  @override
  String atPercentSure(int n) {
    return ' met $n% zekerheid';
  }

  @override
  String youGotThisOne(String sure) {
    return 'Deze had je goed$sure';
  }

  @override
  String youSaidAnswer(String answer, String sure) {
    return 'Je zei $answer$sure';
  }

  @override
  String get swipeForTheNextOne => 'Veeg voor de volgende';

  @override
  String get musicSound => 'Geluid bij muziekkaarten';

  @override
  String get musicSoundIsOff => 'Het geluid van muziekkaarten staat uit.';

  @override
  String get musicSoundTurnOn => 'Aanzetten';

  @override
  String get thatWasTheOnlyOne => 'Dat was de enige';

  @override
  String get lastOne => 'De laatste';

  @override
  String deckEndTitle(String word) {
    return 'Dat waren ze alle $word.';
  }

  @override
  String get deckEndAgain => 'Opnieuw vanaf de eerste';

  @override
  String indexOfN(int i, int n) {
    return '$i/$n';
  }

  @override
  String get couldNotRenderCard => 'De kaart kon niet getekend worden.';

  @override
  String get textCopiedInstead => 'In plaats daarvan is de tekst gekopieerd.';

  @override
  String get copiedToClipboard => 'Gekopieerd naar het klembord.';

  @override
  String get rendering => 'Tekenen…';

  @override
  String get theSourceGoesWithIt => 'De bron gaat mee';

  @override
  String get shareMyDay => 'Delen';

  @override
  String climbedTo(String rung) {
    return 'Vandaag bracht je naar $rung';
  }

  @override
  String rightOfAsked(int right, int asked) {
    return '$right van $asked goed';
  }

  @override
  String saidSure(int sure) {
    return '$sure% zeker';
  }

  @override
  String cardsCameBack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n kaarten die je dagen geleden beantwoordde, terug om te zien of het is blijven hangen',
      one: 'Een kaart die je dagen geleden beantwoordde, terug om te zien of het is blijven hangen',
    );
    return '$_temp0';
  }

  @override
  String get cameBack => 'Weet je het nog?';

  @override
  String get holdACardYouLike => 'Bevalt hij? Houd vast';

  @override
  String likedToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vandaag geliket',
      one: '1 vandaag geliket',
    );
    return '$_temp0';
  }

  @override
  String get liked => 'Geliket';

  @override
  String likedN(int n) {
    return 'Geliket · $n';
  }

  @override
  String get nothingLikedYet => 'Nog niets geliket';

  @override
  String get likeThisPill => 'Deze kaart liken';

  @override
  String get removeFromLiked => 'Uit geliket halen';

  @override
  String get removedFromLiked => 'Uit geliket gehaald.';

  @override
  String get lessLikeThis => 'Minder zoals dit';

  @override
  String get whatYouLikedLandsHere => 'De kaarten die je nog eens zou lezen';

  @override
  String get holdToLikeLandsHere =>
      'Houd een kaart vast die je goed vindt en hij komt hier — en de app geeft je er meer van.';

  @override
  String get tapTheBookmarkLandsHere =>
      'Tik op de bladwijzer van een kaart en hij komt hier — de kaarten die je denken veranderden, bewaard.';

  @override
  String get nudgeTitle => 'Je vijf staan klaar';

  @override
  String get nudgeEveningTitle => 'Nog tijd voor je vijf';

  @override
  String get nudgeBookTitle => 'Gratis deze week';

  @override
  String nudgeBookBody(String title, String author, int minutes) {
    return '$title van $author: de grote ideeën in $minutes minuten.';
  }

  @override
  String get nudgeFreezeTitle => 'Je freeze houdt stand';

  @override
  String nudgeFreezeBody(String question) {
    return 'Gisteren is gedekt. Vandaag: $question';
  }

  @override
  String get nudgeSureTitle => 'Hier was je zeker van';

  @override
  String nudgeSureBody(String question, int sure) {
    return '$question — je zei $sure%.';
  }

  @override
  String nudgeTwoWeeksTitle(int read) {
    return 'Twee weken geleden had je $read kaarten gelezen';
  }

  @override
  String nudgeTwoWeeksBody(int gap, String question) {
    return 'Je zekerheid zat er $gap punten naast. Vandaag: $question';
  }

  @override
  String nudgeTwoWeeksBodyNoGap(int answered, String question) {
    return '$answered beantwoord tot nu toe. Vandaag: $question';
  }

  @override
  String get yourJourney => 'Je reis';

  @override
  String journeySince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Sinds je laatste bezoek, $days dagen geleden',
      one: 'Sinds je laatste bezoek, gisteren',
      zero: 'Sinds je laatste bezoek, eerder vandaag',
    );
    return '$_temp0';
  }

  @override
  String journeySinceMark(String n) {
    return '$n sinds je laatste bezoek';
  }

  @override
  String get thePath => 'Het pad';

  @override
  String get youAreHere => 'JE BENT HIER';

  @override
  String reachedOn(String date) {
    return 'Bereikt op $date';
  }

  @override
  String readSoFar(int n, int of) {
    return '$n van $of tot nu toe gelezen';
  }

  @override
  String nRead(int n) {
    return '$n gelezen';
  }

  @override
  String get topLevel => 'Hoogste niveau';

  @override
  String plusNToday(int n) {
    return '+$n vandaag';
  }

  @override
  String get bySubject => 'Per vak';

  @override
  String get pts => 'punten';

  @override
  String nStillWithYou(int n) {
    return '$n nog bij je';
  }

  @override
  String nMoves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n trucs',
      one: '1 truc',
    );
    return '$_temp0';
  }

  @override
  String get scoreStartsToday => 'Je score begint met de vijf van vandaag.';

  @override
  String get anonymousUsage => 'Gebruiksgegevens';

  @override
  String get anonymousUsageLine =>
      'Hoe de app wordt gebruikt — wat gelezen, bewaard en gezegd wordt, en wat misgaat — zodat de volgende kaarten beter zijn. Nooit je naam, je e-mail of wat je schrijft.';

  @override
  String get usageOn => 'Gedeeld, zonder je naam of je woorden.';

  @override
  String get usageOff => 'Er wordt niets meer gemeten.';

  @override
  String get consentTitle => 'Help je Astute beter te maken?';

  @override
  String get consentLine =>
      'Deel hoe je de app gebruikt — nooit je naam, je e-mail of wat je schrijft.';

  @override
  String get consentCardLine =>
      'We tellen hoe de app gebruikt wordt, zonder reclame en nooit met je naam.';

  @override
  String get consentNo => 'Nee, bedankt';

  @override
  String get consentYes => 'Ja, delen';

  @override
  String consentChangeLater(String profile, String setting) {
    return 'Je kunt dit altijd wijzigen in $profile, onder $setting.';
  }

  @override
  String get genresTitle => 'Welke delen?';

  @override
  String get genresLine =>
      'Tik op een genre om het over te slaan. Houd het vast en de kleinere onderwerpen erin openen er vlak onder.';

  @override
  String get partsOfferLine =>
      'Na een paar dagen ken je de kaarten. Houd per vak de delen die je wilt en laat de rest.';

  @override
  String get partsOfferRow => 'Kies de delen van elk vak die je leuk vindt';

  @override
  String get partsOfferChoose => 'Delen kiezen';

  @override
  String get partsOfferNotNow => 'Niet nu';

  @override
  String get insideGenre => 'Binnenin';

  @override
  String nOfSixOn(int n, int total) {
    return '$n van $total aan';
  }

  @override
  String get offInYourMix => 'niet in jouw mix';

  @override
  String continueGenresOn(int on, int total) {
    return 'Doorgaan · $on van $total genres aan';
  }

  @override
  String get mixRarely => 'Zelden';

  @override
  String get mixSometimes => 'Soms';

  @override
  String get mixOften => 'Vaak';

  @override
  String get mixALot => 'Veel';

  @override
  String get mixFull => 'Vol';

  @override
  String get forYouChip => 'VOOR JOU';

  @override
  String get againChip => 'OPNIEUW';

  @override
  String get magicLine =>
      'Vijf kaarten per dag voor jou gekozen: uit je mix, op jouw niveau, en wat je mist, komt terug. Vanaf morgen.';

  @override
  String get plusCardHeadline => 'Alle vijf van jou.';

  @override
  String get plusCardLine =>
      'Vijf kaarten per dag uit je mix, op jouw niveau. Je reis. Je hele archief.';

  @override
  String get archiveBeforeThisWeek => 'Vóór deze week';

  @override
  String get weekKeptThreeOwn =>
      'Zeven dagen op rij: morgen zijn drie van de vijf van jou.';

  @override
  String get weekKeptSundayFourOwn =>
      'Zeven dagen op rij, en morgen is het zondag: vier van de vijf zijn van jou.';

  @override
  String get topOfTheWeek => 'Top van de week';

  @override
  String get topOfTheMonth => 'Top van de maand';

  @override
  String topIn(String subject) {
    return 'Top in $subject';
  }

  @override
  String get topLineWeek =>
      'Het meest geliket, bewaard en verteld in de afgelopen 7 dagen';

  @override
  String get topLineMonth =>
      'Het meest geliket, bewaard en verteld in de afgelopen 30 dagen';

  @override
  String get topWeek => 'Week';

  @override
  String get topMonth => 'Maand';

  @override
  String topReaders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lezers',
      one: '1 lezer',
    );
    return '$_temp0';
  }

  @override
  String get topPicksTitle => 'De keuze van Astute';

  @override
  String get topPicksLine => 'Goede kaarten om mee te beginnen.';

  @override
  String get readMark => 'Gelezen';

  @override
  String get lovedSinceTheStart => 'Het meest geliefd sinds het begin';

  @override
  String lovedIn(String subject) {
    return 'Het meest geliefd in $subject';
  }

  @override
  String get lovedLine =>
      'Wat lezers het vaakst bewaarden en jij nog niet hebt gelezen';

  @override
  String get forYouShelf => 'Voor jou';

  @override
  String get forYouLine => 'Wat je lezen vooropzet';

  @override
  String get cardComing => 'Laden';

  @override
  String get cardNoSignal => 'Geen verbinding';

  @override
  String get cardNoSignalLine => 'Verschijnt zodra je weer online bent.';

  @override
  String get exploreOffline =>
      'Je bent offline. Dit is Verkennen zoals het het laatst gelezen is.';

  @override
  String get askYourselfCaps => 'VRAAG JEZELF';

  @override
  String get themeMyths => 'Mythes ontkracht';

  @override
  String get themeMythsLine =>
      'Wat bijna iedereen gelooft, en waarom het niet klopt';

  @override
  String get themeParadoxes => 'Paradoxen';

  @override
  String get themeParadoxesLine =>
      'Twee ware dingen die niet allebei waar zouden mogen zijn';

  @override
  String get themeNumbers => 'Verrassende getallen';

  @override
  String get themeNumbersLine => 'Waar het getal de twist is';

  @override
  String get themePractical => 'Vandaag te gebruiken';

  @override
  String get themePracticalLine =>
      'Iets om te proberen, of om in een gesprek te laten vallen, vóór vanavond';

  @override
  String get themeOrigins => 'Waar het vandaan komt';

  @override
  String get themeOriginsLine =>
      'Het begin van dingen die je elke dag gebruikt';

  @override
  String get themeStories => 'Ware verhalen';

  @override
  String get themeStoriesLine => 'Dingen die echt gebeurd zijn';

  @override
  String get storyHint => 'Tik om verder te gaan · houd vast om te pauzeren';

  @override
  String get storyTapOn => 'Tik om verder te gaan';

  @override
  String get storyPrevious => 'Vorige';

  @override
  String get storyClose => 'Verhaal sluiten';

  @override
  String get storySave => 'Bewaren';

  @override
  String get storySaved => 'Bewaard';

  @override
  String get storyShare => 'Delen';

  @override
  String get storyOpenCard => 'Open de kaart';

  @override
  String get themeDebates => 'Kies een kant';

  @override
  String get themeDebatesLine =>
      'Geen goed antwoord, alleen een beter argument';

  @override
  String get themeWorkItOut => 'Reken het uit';

  @override
  String get themeWorkItOutLine =>
      'Raad het getal voordat de kaart het je vertelt';

  @override
  String get themeSeen => 'Om te zien';

  @override
  String get themeSeenLine => 'Kaarten die hun punt tekenen';

  @override
  String get themeSharpest => 'Voor de scherpsten';

  @override
  String get themeSharpestLine => 'De moeilijkste kaarten die er zijn';

  @override
  String get themePast0 => 'De oudheid';

  @override
  String get themePast1 => 'De 17e tot 19e eeuw';

  @override
  String get themePast2 => 'De vorige eeuw';

  @override
  String get themePastLine => 'Elke keer een ander tijdperk';

  @override
  String get themePlace0 => 'Azië en het Midden-Oosten';

  @override
  String get themePlace1 => 'Amerika';

  @override
  String get themePlace2 => 'Europa';

  @override
  String get themePlaceLine => 'Elke keer een ander deel van de wereld';

  @override
  String get themeTrueOrFalse => 'Waar of niet waar?';

  @override
  String get themeTrueOrFalseLine =>
      'Beslis voor je omdraait. De meesten zitten fout';

  @override
  String get themeReasoning => 'Alleen redeneren';

  @override
  String get themeReasoningLine =>
      'Niets om te onthouden: alleen een manier om het te doordenken';

  @override
  String get themeIdeas => 'Grote ideeën';

  @override
  String get themeIdeasLine => 'De theorie achter dingen, één idee tegelijk';

  @override
  String get themeCurious => 'Gewoon nieuwsgierig';

  @override
  String get themeCuriousLine => 'Voor het plezier van het waarom';

  @override
  String get themeMoving => 'In beweging';

  @override
  String get themeMovingLine => 'Wat nu verandert, en waarom het ertoe doet';

  @override
  String get themeHowItWorks => 'Hoe het echt werkt';

  @override
  String get themeHowItWorksLine =>
      'Het mechanisme achter iets wat je elke dag ziet';

  @override
  String get themePuzzles => 'Puzzels';

  @override
  String get themePuzzlesLine => 'Raadsels voor een pen en een minuut';

  @override
  String weekRecapMore(int n) {
    return 'Nog $n uit je week met Astute+';
  }

  @override
  String get weekReviewTitle => 'Herhaal de week';

  @override
  String get weekReviewLine =>
      'De vragen van je kaarten van deze week. Beantwoord ze opnieuw: zo blijven ze hangen.';

  @override
  String get weekReviewGo => 'Herhalen';

  @override
  String get weekReviewNone =>
      'De kaarten die je deze week leest, komen hier terug om te herhalen.';

  @override
  String get plusInTheApp =>
      'Astute+ zit in de app: download Astute op iPhone of Android om je gratis proefperiode te starten.';

  @override
  String get purchaseComplete => 'Aankoop voltooid.';

  @override
  String get trialStartedTitle => 'Gratis proefperiode gestart.';

  @override
  String get successWelcome =>
      'Welkom bij Astute+. De vijf kaarten van vandaag staan klaar.';

  @override
  String successWelcomeNamed(String name) {
    return 'Welkom bij Astute+, $name. De vijf kaarten van vandaag staan klaar.';
  }

  @override
  String get successWelcomeTomorrow =>
      'Welkom bij Astute+. De vijf van morgen zijn helemaal van jou.';

  @override
  String successWelcomeTomorrowNamed(String name) {
    return 'Welkom bij Astute+, $name. De vijf van morgen zijn helemaal van jou.';
  }

  @override
  String get successFiveCards => '5 kaarten per dag';

  @override
  String get successArchive => 'Volledig archief';

  @override
  String successPlanName(String plan) {
    return 'Astute+ $plan';
  }

  @override
  String successFreeUntil(String date, String price, String suffix) {
    return 'Gratis tot $date, daarna $price$suffix';
  }

  @override
  String successRenewsLine(String date, String price, String suffix) {
    return 'Verlengt op $date · $price$suffix';
  }

  @override
  String get successReceipt => 'Bon';

  @override
  String get letsStart => 'Aan de slag';

  @override
  String successFootFirstCharge(String date) {
    return 'Eerste betaling op $date · altijd opzegbaar';
  }

  @override
  String successFootRenews(String date) {
    return 'Verlengt op $date · altijd opzegbaar';
  }

  @override
  String get tryToday => 'PROBEER HET VANDAAG';

  @override
  String minutesShort(int n) {
    return '$n MIN';
  }

  @override
  String get sideOr => 'of';

  @override
  String get nextStep => 'Volgende stap';

  @override
  String get showAllSteps => 'Alles tonen';

  @override
  String get revealSeePicture => 'Bekijk de tekening';

  @override
  String get revealPlayScene => 'Probeer het zelf';

  @override
  String get revealBackToAnswer => 'Terug naar het antwoord';

  @override
  String get revealShowWorking => 'Toon de uitwerking';

  @override
  String get sceneLockIn => 'Bevestigen';

  @override
  String get placeItDrag => 'Sleep langs de liniaal.';

  @override
  String get placeItHappy => 'Tevreden zo?';

  @override
  String get placeItEstimate => 'Je schatting';

  @override
  String get placeItNotSet => 'nog niet gezet';

  @override
  String get placeItLock => 'Mijn schatting bevestigen';

  @override
  String get sceneYou => 'JIJ';

  @override
  String get sceneTruth => 'ECHT';

  @override
  String get sceneTryAgain => 'Opnieuw';

  @override
  String get sceneDrawHint => 'Teken je gok met je vinger';

  @override
  String get sceneHoldHint => 'Ingedrukt houden';

  @override
  String get sceneSwipeHint => 'Veeg of tik';

  @override
  String get sceneCluesHint => 'Kies nu, of draai de volgende aanwijzing om';

  @override
  String get sceneNextClue => 'Volgende aanwijzing';

  @override
  String get sceneTranslateHint => 'Tik op een gemarkeerde zin';

  @override
  String get sceneTrickHint => 'Tik op het deel dat misleidt';

  @override
  String get sceneWhyHint => 'Blijf tikken, tot de wortel';

  @override
  String get sceneTapToPick => 'Tik je keuze';

  @override
  String get sceneShowMe => 'Laat zien';

  @override
  String get sceneYourGuess => 'Jouw gok';

  @override
  String sceneNOfM(int n, int m) {
    return '$n van $m';
  }

  @override
  String get reportProblem => 'Een probleem melden';

  @override
  String get reportedThanks => 'Gemeld. Bedankt.';

  @override
  String get reportTitle => 'Wat klopt er niet aan deze kaart?';

  @override
  String get reportLead =>
      'We controleren elke melding aan de hand van de bronnen en verbeteren de kaart.';

  @override
  String get reportFact => 'Een feit klopt niet';

  @override
  String get reportAnswer => 'Het als goed gemarkeerde antwoord is fout';

  @override
  String get reportSource => 'De bron onderbouwt het niet';

  @override
  String get reportUnclear => 'Het is onduidelijk';

  @override
  String get reportTypo => 'Een typfout of een kapotte regel';

  @override
  String get reportOther => 'Iets anders';

  @override
  String get reportNoteHint =>
      'Alles wat ons helpt het te controleren (optioneel)';

  @override
  String get reportSend => 'Versturen';

  @override
  String get reportSentToast => 'Bedankt. We kijken ernaar.';

  @override
  String get journeyPointsOff => 'punten ernaast';

  @override
  String journeyOffNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n antwoorden met hoe zeker, en het wordt gemeten.',
      one: 'Nog één antwoord met hoe zeker, en het wordt gemeten.',
    );
    return '$_temp0';
  }

  @override
  String get journeyYourScore => 'Je score';

  @override
  String journeyPointsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'punten',
      one: 'punt',
    );
    return '$_temp0';
  }

  @override
  String journeyGainedIn(String n) {
    return '+$n in 4 weken';
  }

  @override
  String journeyWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Deze week heb je tot nu toe $n punten verdiend.',
      one: 'Deze week heb je tot nu toe 1 punt verdiend.',
    );
    return '$_temp0';
  }

  @override
  String journeyWeekOf(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In de week van $date verdiende je $n punten.',
      one: 'In de week van $date verdiende je 1 punt.',
    );
    return '$_temp0';
  }

  @override
  String journeyCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten',
      one: '1 kaart',
    );
    return '$_temp0';
  }

  @override
  String journeyScoreCaption(String date) {
    return 'Je score aan het eind van elke week sinds $date. Tik op een punt om die week te zien.';
  }

  @override
  String journeyLevelOf(int n, int of) {
    return 'Niveau $n van $of';
  }

  @override
  String journeyStepFrom(String what, String rung) {
    return '$what\ntot $rung';
  }

  @override
  String journeyToGoCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten',
      one: '1 kaart',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n antwoorden',
      one: '1 antwoord',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n antwoorden met hoe zeker',
      one: '1 antwoord met hoe zeker',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten vastgehouden',
      one: '1 kaart vastgehouden',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punten',
      one: '1 punt',
    );
    return '$_temp0';
  }

  @override
  String get journeyWorth => 'Waarde';

  @override
  String journeyBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n boeken',
      one: '1 boek',
    );
    return '$_temp0';
  }

  @override
  String journeyOrDocumentaries(int h) {
    return 'of $h u documentaires';
  }

  @override
  String journeyToFirstBook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'nog $n tot het eerste boek',
      one: 'nog 1 tot het eerste boek',
    );
    return '$_temp0';
  }

  @override
  String get journeyInARow => 'Op rij';

  @override
  String journeyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String journeyBestActive(int best, int active, int days) {
    return 'Record $best · $active van $days';
  }

  @override
  String journeySubjectsOf(int n, int of) {
    return '$n van $of';
  }

  @override
  String journeySubjectsDashed(String month) {
    return 'vakken · gestippeld: $month';
  }

  @override
  String get journeySubjects => 'vakken';

  @override
  String get journeyHowHard => 'Hoe moeilijk';

  @override
  String get journeyOfThree => 'van 3';

  @override
  String get journeyHardNow => 'De kaarten die je opent.';

  @override
  String journeyHardThen(String v, String month) {
    return 'De kaarten die je opent. $v in $month';
  }

  @override
  String get journeyReadingTime => 'Leestijd';

  @override
  String journeyHoursMinutes(int h, String m) {
    return '$h u $m';
  }

  @override
  String journeyMinutes(int m) {
    return '$m min';
  }

  @override
  String journeyMinAWeek(int now, int was) {
    return '$now min per week, eerst $was min';
  }

  @override
  String journeyMinThisWeek(int m) {
    return '$m min deze week';
  }

  @override
  String journeyPointsOffFrom(int was) {
    return 'punten ernaast, was $was';
  }

  @override
  String journeyRungOrLess(String rung, int n) {
    return '$rung · max. $n';
  }

  @override
  String get journeyRightWhenSure => 'Goed als je zeker bent';

  @override
  String journeyFromIn(String v, String month) {
    return 'Was $v in $month';
  }

  @override
  String get journeyMovesTitle => 'Trucs die je herkent';

  @override
  String get journeySureEmpty =>
      'Verschijnt zodra je met 80% of meer antwoordt.';

  @override
  String get journeyMovesEmpty =>
      'Verschijnt zodra je een truc op twee kaarten herkent.';

  @override
  String get journeyMissedEmpty =>
      'Zes antwoorden in een tweede vak, en het wordt gemeten.';

  @override
  String get journeyFillsAsYouRead => 'Vult zich terwijl je leest.';

  @override
  String journeyOfN(int n) {
    return 'van $n';
  }

  @override
  String journeyNewest(String name) {
    return 'Nieuwste: $name';
  }

  @override
  String journeyStillWithYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'kaarten nog bij je',
      one: 'kaart nog bij je',
    );
    return '$_temp0';
  }

  @override
  String journeyRecallDays(int right, int of, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: 'een dag',
    );
    return '$right van $of na $_temp0';
  }

  @override
  String journeyRecallWeeks(int right, int of, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weken',
      one: 'een week',
    );
    return '$right van $of na $_temp0';
  }

  @override
  String journeyActiveDays(int active, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      one: '1 dag',
    );
    return '$active van $_temp0';
  }

  @override
  String get journeyMostlyMorning => 'Vooral \'s ochtends';

  @override
  String get journeyMostlyAfternoon => 'Vooral \'s middags';

  @override
  String get journeyMostlyEvening => 'Vooral \'s avonds';

  @override
  String get journeyMostlyNight => 'Vooral \'s nachts';

  @override
  String get journeyInTime => 'Door de tijd';

  @override
  String journeyYears(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString jaar';
  }

  @override
  String journeyFromEra(String era) {
    return 'van $era tot nu';
  }

  @override
  String get journeyEraAncient => 'de oudheid';

  @override
  String get journeyEraMedieval => 'de middeleeuwen';

  @override
  String get journeyEraEarlyModern => 'de 16e eeuw';

  @override
  String get journeyEraNineteenth => 'de 19e eeuw';

  @override
  String get journeyEraTwentieth => 'de 20e eeuw';

  @override
  String get journeyEraRecent => '2000';

  @override
  String get journeyInPlace => 'Over de wereld';

  @override
  String journeyRegions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n regio\'s',
      one: '1 regio',
    );
    return '$_temp0';
  }

  @override
  String journeyPlacesAndSpace(String list) {
    return '$list en de ruimte';
  }

  @override
  String get journeyRegionAmericas => 'Amerika';

  @override
  String get journeyRegionEurope => 'Europa';

  @override
  String get journeyRegionAsia => 'Azië';

  @override
  String get journeyRegionOceania => 'Oceanië';

  @override
  String get journeyRegionAfrica => 'Afrika';

  @override
  String get journeyRegionMiddleEast => 'Midden-Oosten';

  @override
  String get journeyTopics => 'Onderwerpen';

  @override
  String journeyMet(int n) {
    return '$n ontdekt';
  }

  @override
  String journeyTopicsMost(int n, String subject) {
    return '$n daarvan in $subject';
  }

  @override
  String get journeyWords => 'Woorden';

  @override
  String journeyNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nieuwe',
      one: '1 nieuw',
    );
    return '$_temp0';
  }

  @override
  String get anotherOne => 'Nog een';

  @override
  String answerIs(String said) {
    return 'Antwoord: $said';
  }

  @override
  String get answeredAlready => 'Al beantwoord';

  @override
  String get anyCard => 'Elk vak, elke plank, één kaart';

  @override
  String betN(int n) {
    return '$n inzetten';
  }

  @override
  String get betWord => 'Inzetten';

  @override
  String get biggerLabel => 'Groter';

  @override
  String get biggerYouGotIt => 'Groter · goed';

  @override
  String cameBackAfterDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Na $n dagen',
      one: 'Na een dag',
    );
    return '$_temp0';
  }

  @override
  String get cameBackAfterWeek => 'Na een week';

  @override
  String cameBackAfterWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Na $n weken',
      one: 'Na een week',
    );
    return '$_temp0';
  }

  @override
  String get check => 'Controleer';

  @override
  String closerDone(String said, int right, int steps) {
    return 'Het is $said. Je had er $right van de $steps goed.';
  }

  @override
  String closerNoLess(String v) {
    return 'Nee: het is minder dan $v.';
  }

  @override
  String closerNoMore(String v) {
    return 'Nee: het is meer dan $v.';
  }

  @override
  String get closerStart => 'Drie stappen om het in te sluiten.';

  @override
  String closerYesLess(String v) {
    return 'Goed: het is minder dan $v.';
  }

  @override
  String closerYesMore(String v) {
    return 'Goed: het is meer dan $v.';
  }

  @override
  String get didYouKnow => 'Wist je dat?';

  @override
  String get didYouKnowLine =>
      'Draai hem om: nieuw voor je, of wist je het al?';

  @override
  String get dragToSet => 'Sleep om in te stellen';

  @override
  String get dykAgain => 'Opnieuw';

  @override
  String dykKnew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wist je al',
      one: '1 wist je al',
      zero: 'Geen wist je al',
    );
    return '$_temp0';
  }

  @override
  String dykNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nieuw voor je',
      one: '1 nieuw voor je',
      zero: 'Niets nieuws vandaag',
    );
    return '$_temp0';
  }

  @override
  String get eraShortAncient => 'Oudheid';

  @override
  String get eraShortEarlyModern => '1500–1800';

  @override
  String get eraShortMedieval => 'Middeleeuwen';

  @override
  String get eraShortNineteenth => '19e eeuw';

  @override
  String get eraShortRecent => '21e eeuw';

  @override
  String get eraShortTwentieth => '20e eeuw';

  @override
  String get fewCards => 'In een paar kaarten';

  @override
  String get fewCardsLine =>
      'Als één kaart niet genoeg is om het uit te leggen';

  @override
  String get firstLabel => 'Sinds';

  @override
  String get forYouNow => 'Voor jou, nu';

  @override
  String get hardBadge => 'Moeilijk';

  @override
  String hidesIn(String where) {
    return 'Thema: $where';
  }

  @override
  String get howSure => 'Hoe zeker ben ik, en waarom?';

  @override
  String inRange(int pts, String said) {
    return 'Raak: +$pts punten. Het is $said.';
  }

  @override
  String inYourMoves(int n) {
    return 'In je zetten · $n×';
  }

  @override
  String itIs(String said) {
    return 'Het is $said.';
  }

  @override
  String get knewIt => 'Wist ik al';

  @override
  String get less => 'Minder';

  @override
  String get lookFirst => 'Kijk naar de grafiek voor je de kop gelooft.';

  @override
  String minutesLabel(int n) {
    return '$n min';
  }

  @override
  String missedRange(String said) {
    return 'Mis: het is $said.';
  }

  @override
  String get modeBigger => 'Wat is groter?';

  @override
  String get modeCloser => 'Steeds dichterbij';

  @override
  String get modePick => 'Kies er een';

  @override
  String get modeRange => 'Zet in op een bereik';

  @override
  String get modeSlide => 'Schuif';

  @override
  String get modeStake => 'Plaats je inzet';

  @override
  String get monthShelfLine =>
      'Elke maand een nieuw vak, voor iedereen hetzelfde';

  @override
  String moodMeta(int cards, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards kaarten',
      one: '1 kaart',
    );
    return '$_temp0 · $minutes min';
  }

  @override
  String get moodTime => 'Je tijd';

  @override
  String get moodTitle => 'Jouw stemming, jouw minuten';

  @override
  String get moodTone => 'Toon';

  @override
  String get more => 'Meer';

  @override
  String moreOrLess(String v) {
    return 'Meer of minder dan $v?';
  }

  @override
  String get moveComparedToWhat => 'Veel of weinig?';

  @override
  String get moveComparedToWhatLine =>
      '‘30% meer’ zegt niets zolang je niet weet: vergeleken waarmee?';

  @override
  String get askingTitle => 'Uit elk vak een vraag';

  @override
  String askingIn(String subject) {
    return 'Vragen over $subject';
  }

  @override
  String get askingLine =>
      'Voor iedereen hetzelfde. Eerst antwoorden, dan het waarom';

  @override
  String get moveSampling => 'Wie ontbreekt er in de data?';

  @override
  String get moveSamplingLine =>
      'Elke statistiek telt sommige mensen en mist andere. Wie er ontbreekt, kan het antwoord omdraaien';

  @override
  String nOfM(int at, int of) {
    return '$at van $of';
  }

  @override
  String get newMove => 'Nieuw voor je';

  @override
  String get newToMe => 'Nieuw voor mij';

  @override
  String get notEnoughPoints => 'Niet genoeg punten';

  @override
  String get notSureLine => 'Eén kaart van ergens in Astute';

  @override
  String get notSureTitle => 'Weet je niet waar je moet beginnen?';

  @override
  String get openWord => 'Openen';

  @override
  String get pickOneFirst => 'Kies er eerst een';

  @override
  String rangeWidth(int w, int pts) {
    return '±$w · $pts pt';
  }

  @override
  String get rightLastTime => 'Vorige keer goed';

  @override
  String get sayFalse => 'Niet waar';

  @override
  String get sayTrue => 'Waar';

  @override
  String get seriesAnchors => 'Eerste indrukken';

  @override
  String get seriesGrowth => 'Getallen die op hol slaan';

  @override
  String seriesMeta(int n, int m) {
    return '$n kaarten · ongeveer $m min';
  }

  @override
  String get seriesOdds => 'Kansen die liegen';

  @override
  String get seriesRetold => 'Geschiedenis, opnieuw verteld';

  @override
  String seriesStrand(String name) {
    return '$name, in een paar kaarten';
  }

  @override
  String get seriesStudies => 'Waarom onderzoek misleidt';

  @override
  String showAllN(int n) {
    return 'Alle $n tonen';
  }

  @override
  String get showFewer => 'Minder tonen';

  @override
  String get sixtyAgain => 'Nog een keer';

  @override
  String sixtyIn(int s) {
    return 'in $s seconden';
  }

  @override
  String get sixtyLine => 'Acht keer waar of niet waar. Ga op je gevoel af';

  @override
  String get sixtyPerfect => 'Alle acht goed.';

  @override
  String sixtyScore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tot nu toe $n goed',
      one: 'Tot nu toe 1 goed',
      zero: 'Nog geen goed',
    );
    return '$_temp0';
  }

  @override
  String get sixtySecondsFor => 'seconden voor acht\nkeer waar of niet waar';

  @override
  String sixtySecondsLeft(int s) {
    return '$s s';
  }

  @override
  String get sixtyStart => 'Start';

  @override
  String get sixtyTimeUp => 'voordat de tijd om was';

  @override
  String get sixtyTitle => 'Zestig seconden';

  @override
  String slideOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Je zat er $n punten naast.',
      one: 'Je zat er 1 punt naast.',
      zero: 'Precies goed.',
    );
    return '$_temp0';
  }

  @override
  String get stakeLabel => 'Inzet';

  @override
  String stepOf(int at, int of) {
    return 'Stap $at van $of';
  }

  @override
  String get surpriseMe => 'Verras me';

  @override
  String get tapIfBigger => 'Tik als groter';

  @override
  String get tapToTurn => 'Tik om om te draaien';

  @override
  String get tfRight => 'Goed. Open hem voor het waarom.';

  @override
  String tfWrong(String side) {
    return 'Het is $side. Open hem voor het waarom.';
  }

  @override
  String theAnswer(String said) {
    return 'Het antwoord: $said.';
  }

  @override
  String leanHint(String or) {
    return 'Schuif het ‘$or’ naar waar jij staat';
  }

  @override
  String leanHow(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '1': 'een beetje',
      '2': 'alles afwegend',
      '3': 'beslist',
      'other': 'helemaal',
    });
    return '$_temp0';
  }

  @override
  String leanSays(String side, String how) {
    return '$side, $how';
  }

  @override
  String leanTook(String side) {
    return 'Je koos $side';
  }

  @override
  String leanVerdict(String says) {
    return '$says. Open hem voor de andere kant.';
  }

  @override
  String get spotTitle => 'Welke is niet waar?';

  @override
  String get spotLine => 'Vier beweringen. Drie zijn waar, één is niet waar.';

  @override
  String get spotPrompt => 'Tik op de bewering die volgens jou niet klopt';

  @override
  String get spotConfirm => 'Deze is niet waar';

  @override
  String get spotFound => 'Gevonden. De andere drie zijn waar.';

  @override
  String get spotMissed =>
      'Niet deze: die is waar. De onware is doorgestreept.';

  @override
  String get spotWhy => 'Tik op een ervan om te lezen waarom';

  @override
  String get spotYours => 'Jouw keuze';

  @override
  String get todayLabel => 'Vandaag';

  @override
  String get toneCurious => 'Nieuwsgierig';

  @override
  String get toneLight => 'Licht';

  @override
  String get toneSerious => 'Serieus';

  @override
  String get toneTough => 'Pittig';

  @override
  String get unmaskBack => 'Toon zoals gepubliceerd';

  @override
  String get unmaskFlipped => 'Draai hem goed om';

  @override
  String get unmaskLine => 'Dezelfde getallen, een ander beeld';

  @override
  String get unmaskStretched => 'Gebruik een eerlijke schaal';

  @override
  String get unmaskTitle => 'Ontmasker de grafiek';

  @override
  String get unmaskTotals => 'Maak de vergelijking eerlijk';

  @override
  String get unmaskTruncated => 'Laat de as bij nul beginnen';

  @override
  String get unmaskWindow => 'Toon de hele reeks';

  @override
  String get unmaskMisleadTitle => 'Grafieken die misleiden';

  @override
  String get unmaskMisleadLine =>
      'De cijfers kloppen. De truc zit in de tekening.';

  @override
  String get unmaskAsk => 'Deze grafiek misleidt. Zie je hoe?';

  @override
  String get unmaskShowTrick => 'Toon de truc';

  @override
  String get unmaskHideTrick => 'Verberg de truc';

  @override
  String get unmaskOriginal => 'Origineel';

  @override
  String get unmaskCorrected => 'Gecorrigeerd';

  @override
  String unmaskTrickTruncated(String from) {
    return 'De as begint bij $from, niet bij nul.';
  }

  @override
  String unmaskTrickZoomed(String low, String high) {
    return 'De as loopt maar van $low tot $high, dus een kleine verandering lijkt enorm.';
  }

  @override
  String unmaskTrickWide(String low, String high) {
    return 'De as loopt van $low tot $high, dus een echte verandering lijkt vlak.';
  }

  @override
  String unmaskTrickWindow(String shown, String all) {
    return 'Je ziet alleen $shown, maar de cijfers beslaan $all.';
  }

  @override
  String get unmaskTrickTotals =>
      'Hij vergelijkt kale totalen, geen eerlijke maat.';

  @override
  String get unmaskTrickFlippedRise =>
      'De as staat op zijn kop, dus een stijging lijkt een daling.';

  @override
  String get unmaskTrickFlippedFall =>
      'De as staat op zijn kop, dus een daling lijkt een stijging.';

  @override
  String get whatIfTrue => 'Wat als het waar is?';

  @override
  String get whatIfTrueLine => 'Kaarten die blijven werken nadat je ze sluit';

  @override
  String get whatYouBelieve => 'Wat je gelooft';

  @override
  String get wrongLastTime => 'Vorige keer fout';

  @override
  String youLose(int n) {
    return 'Je verliest $n.';
  }

  @override
  String youWin(int n) {
    return 'Je wint $n.';
  }

  @override
  String get yourPick => 'Jouw keuze';

  @override
  String placeNearYou(String place) {
    return 'Bij jou in de buurt · $place';
  }

  @override
  String placeYourRegion(String place) {
    return 'Jouw regio · $place';
  }

  @override
  String placeYourCountry(String place) {
    return 'Jouw land · $place';
  }

  @override
  String get sundayOneMore => 'Zondag: één extra, voor jou gekozen';

  @override
  String get whereYouLive => 'Waar je woont';

  @override
  String get whereYouLiveLine => 'Eerst je stad, dan je regio, dan je land';

  @override
  String get whereYouLiveAsk =>
      'Kaarten over je stad, je regio en je land: hooguit één per dag, en deze plank. Alleen de stad wordt bewaard, nooit waar je precies bent.';

  @override
  String get whereYouLiveSwitchOn => 'Aanzetten';

  @override
  String get gateUpdateTitle => 'Werk Astute bij';

  @override
  String gateUpdateLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'De nieuwe staat klaar in de App Store',
      'google': 'De nieuwe staat klaar in Google Play',
      'other': 'De nieuwe staat klaar in je appwinkel',
    });
    return 'Met deze versie kun je niet verder. $_temp0, met je kaarten en je reeks precies zoals je ze achterliet.';
  }

  @override
  String get gateUpdateButton => 'Bijwerken';

  @override
  String get gateSoftTitle => 'Er is een nieuwe versie van Astute';

  @override
  String gateSoftLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Ze staat klaar in de App Store.',
      'google': 'Ze staat klaar in Google Play.',
      'other': 'Ze staat klaar in je appwinkel.',
    });
    return '$_temp0 Bijwerken duurt maar even, en je kaarten en je reeks blijven zoals ze zijn.';
  }

  @override
  String get gateSoftLater => 'Later';

  @override
  String get gatePauseTitle => 'Astute neemt even pauze';

  @override
  String get gatePauseLine =>
      'We zetten achter de schermen iets recht. Alles wat je hebt gedaan, is veilig. Probeer het zo nog eens.';

  @override
  String get gatePauseTrying => 'Opnieuw proberen…';

  @override
  String get gatePauseStill =>
      'Nog steeds pauze. Probeer het over een paar minuten nog eens.';

  @override
  String purposeReadOrDoCount(int toDo, int toRead) {
    return '$toDo om te doen, $toRead om te lezen';
  }

  @override
  String purposeShelfCount(int toDo, int toRead) {
    return '$toDo om te doen · $toRead om te lezen';
  }

  @override
  String get purposeFilterToRead => 'Lezen';

  @override
  String get purposeFilterToDo => 'Doen';

  @override
  String purposeVerb(String verb) {
    String _temp0 = intl.Intl.selectLogic(verb, {
      'trueFalse': 'Waar of niet waar',
      'pick': 'Kies er een',
      'typeNumber': 'Typ een getal',
      'bet': 'Gok het getal',
      'side': 'Kies een kant',
      'youFirst': 'Jij eerst',
      'moveIt': 'Schuif en kijk',
      'whatNext': 'Wat gebeurt er dan?',
      'spotTrick': 'Vind de truc',
      'drawIt': 'Teken het',
      'sortThem': 'Sorteer ze',
      'putInOrder': 'Zet ze op volgorde',
      'holdIt': 'Houd vast',
      'growSample': 'Laat de steekproef groeien',
      'askWhy': 'Vraag waarom',
      'sayPlainly': 'Zeg het simpel',
      'pairUp': 'Koppel ze',
      'followClues': 'Volg de aanwijzingen',
      'look': 'Kijk gewoon',
      'listen': 'Luister',
      'other': '$verb',
    });
    return '$_temp0';
  }

  @override
  String purposeVerbRead(int n) {
    return 'Lezen · $n min';
  }

  @override
  String get purposeCommitNote =>
      'Antwoord hier en open dan de kaart om te zien of je gelijk had. Een gok waar je je aan vastlegt, blijft langer hangen.';

  @override
  String get purposeCommitTitle => 'Eerst antwoorden';

  @override
  String get purposeCommitLine => 'Zeg wat je denkt en open dan de kaart';

  @override
  String get purposeInYourHeadLine =>
      'Een getal om uit je hoofd uit te rekenen';

  @override
  String get purposeInYourHead => 'Uit je hoofd';

  @override
  String get purposeMoveKicker => 'Een zet';

  @override
  String purposeMoveNew(int points) {
    return 'Nieuw · +$points als je hem beheerst';
  }

  @override
  String purposeMoveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Basisfrequenties',
      'survivorship': 'Overlevingsbias',
      'regression': 'Terug naar het gemiddelde',
      'confirmation': 'Bevestiging',
      'anchoring': 'Ankeren',
      'sampling': 'Steekproef',
      'confounding': 'Verstorende factor',
      'counterfactual': 'Vergeleken met wat',
      'multipleComparisons': 'Veel pogingen',
      'availability': 'Beschikbaarheid',
      'sunkCost': 'Verzonken kosten',
      'conjunction': 'Conjunctie',
      'conditional': 'Voorwaardelijke kans',
      'independence': 'Onafhankelijkheid',
      'coincidence': 'Toeval',
      'exponential': 'Exponentiële groei',
      'reflection': 'Het snelle antwoord',
      'simpson': 'Totalen',
      'estimation': 'Schatten',
      'computation': 'Uitrekenen',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Hoe nauwkeurig een test is, zegt niet hoe waarschijnlijk het bij jou is',
      'survivorship': 'De data die je hebt, zijn de data die het overleefden',
      'regression': 'Uitschieters keren vanzelf terug naar het gemiddelde',
      'confirmation': 'Een ja zoeken is geen test',
      'anchoring': 'Het eerste getal dat valt, verschuift elk getal daarna',
      'sampling': 'Wie in de steekproef belandde, bepaalt wat die kan zeggen',
      'confounding': 'Misschien veroorzaakt iets anders allebei',
      'counterfactual': 'Een verandering zegt niets zonder controlegroep',
      'multipleComparisons': 'Test genoeg dingen en er slaagt er een',
      'availability': 'Makkelijk voor te stellen is niet hetzelfde als vaak',
      'sunkCost':
          'Uitgegeven is uitgegeven; alleen over de rest valt te beslissen',
      'conjunction':
          'Details maken een verhaal geloofwaardiger en minder waarschijnlijk',
      'conditional': 'Wat je verteld is, verandert de kansen',
      'independence': 'Toeval heeft geen geheugen',
      'coincidence': 'Zeldzaam wordt gewoon als er veel pogingen zijn',
      'exponential': 'Niemand heeft gevoel voor verdubbelen',
      'reflection':
          'Het antwoord dat het eerst komt, is het antwoord om te controleren',
      'simpson': 'Een geheel kan overhellen waar geen enkel deel overhelt',
      'estimation':
          'Hak het onbeantwoordbare op in dingen die je kunt schatten',
      'computation': 'Een probleem dat je echt kunt afmaken',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveAsk(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Hoe vaak kwam het eigenlijk voor?',
      'survivorship': 'Wat haalde de data nooit?',
      'regression': 'Is het gewoon een uitschieter die terugkeert?',
      'confirmation': 'Wat zou me ongelijk geven?',
      'anchoring': 'Welk getal kwam eerst?',
      'sampling': 'Wie werd er geteld?',
      'confounding': 'Wat kan allebei veroorzaken?',
      'counterfactual': 'Vergeleken met wat?',
      'multipleComparisons': 'Hoeveel dingen zijn er geprobeerd?',
      'availability':
          'Komt het vaak voor, of is het alleen makkelijk voor te stellen?',
      'sunkCost': 'Wat valt er vanaf hier nog te beslissen?',
      'conjunction': 'Maakt elk detail het minder waarschijnlijk?',
      'conditional': 'Wat verandert het dat ik dat weet?',
      'independence': 'Verandert de vorige uitkomst de volgende?',
      'coincidence': 'Hoeveel kansen waren er?',
      'exponential': 'Wat gebeurt er als het nog eens verdubbelt?',
      'reflection': 'Is het eerste antwoord het goede?',
      'simpson': 'Helt elk deel dezelfde kant op?',
      'estimation': 'Wat kan ik onderweg schatten?',
      'computation': 'Kan ik het stap voor stap uitrekenen?',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String get purposeStepAbove => 'Een trede hoger';

  @override
  String get purposeStepAboveLine => 'Moeilijker dan wat je meestal leest';

  @override
  String purposeThinTitle(String subject) {
    return 'Het minst gelezen: $subject';
  }

  @override
  String purposeThinLine(int percent, String subject) {
    return '$percent% van $subject gelezen, je laagste';
  }

  @override
  String get purposeOtherSide => 'De andere kant';

  @override
  String get purposeOtherSideLine =>
      'Je koos een kant. Dit is het sterkste argument ertegen';

  @override
  String purposeYouSaid(String side) {
    return 'Jij zei $side';
  }

  @override
  String purposeCaseFor(String side) {
    return 'Wat er voor ‘$side’ pleit';
  }

  @override
  String get purposeMechanism => 'Het mechanisme';

  @override
  String purposeMovingUpdated(String date) {
    return 'Bijgewerkt op $date';
  }

  @override
  String get purposeMovingYears => 'Kan over een paar jaar veranderen';

  @override
  String get purposeMovingMonths => 'Kan dit jaar nog veranderen';

  @override
  String get purposeWhy => 'Ah, dáárom';

  @override
  String get purposeWhyLine => 'Eén mechanisme, uitgelegd tot het klikt';

  @override
  String purposeWhyBand(int n) {
    return 'Het waarom · $n min';
  }

  @override
  String get purposeMe => 'Dat ben ik';

  @override
  String get purposeMeLine => 'Dingen die je doet zonder het te merken';

  @override
  String get purposeMeFooter => 'Markeer de kaarten waarin je jezelf herkent.';

  @override
  String purposeMeMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten gemarkeerd met ‘Dat ben ik’.',
      one: 'Eén kaart gemarkeerd met ‘Dat ben ik’.',
    );
    return '$_temp0';
  }

  @override
  String get purposeAboutYou => 'Nieuw voor mij, en over mij';

  @override
  String get purposeAboutYouLine => 'Je lichaam, je gezondheid, je kansen';

  @override
  String get purposeHeadline => 'In een kop';

  @override
  String get purposeHeadlineLine =>
      'Onderzoeken en beweringen die beter klinken dan ze zijn';

  @override
  String get purposeTheClaim => 'De bewering';

  @override
  String get purposeNumber => 'In een getal';

  @override
  String get purposeNumberLine =>
      'Kansen en percentages die een tweede blik verdienen';

  @override
  String get purposeOutOfWhat => 'Op hoeveel?';

  @override
  String get purposeOffer => 'In een aanbieding';

  @override
  String get purposeOfferLine => 'Prijzen, deals en wie er echt betaalt';

  @override
  String get purposeArgument => 'In een discussie';

  @override
  String get purposeArgumentLine => 'Waar de redenering uitglijdt';

  @override
  String purposeKeepHeading(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Eén vraag die de meeste hiervan doorziet',
      '2': 'Twee vragen die de meeste hiervan doorzien',
      '3': 'Drie vragen die de meeste hiervan doorzien',
      '4': 'Vier vragen die de meeste hiervan doorzien',
      '5': 'Vijf vragen die de meeste hiervan doorzien',
      'other': '$n vragen die de meeste hiervan doorzien',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Geld',
      'work': 'Werk en tijd',
      'clock': 'Tijd',
      'body': 'Je lichaam',
      'relationships': 'Relaties',
      'belief': 'Wat je gelooft',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeQuestion(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Betaal ik voor wat ik echt gebruik?',
      'work': 'Wat zou morgen makkelijker laten beginnen?',
      'clock': 'Waar gaat mijn tijd echt naartoe?',
      'body': 'Klopt wat ik over mijn lichaam weet nog?',
      'relationships': 'Wat hebben de mensen om me heen echt nodig?',
      'belief': 'Hoe zeker ben ik, en waarom?',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeChip(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Geld',
      'work': 'Werk',
      'clock': 'Tijd',
      'body': 'Lichaam',
      'relationships': 'Relaties',
      'belief': 'Wat ik geloof',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get purposeLifeAsk => 'Waarover wil je betere vragen?';

  @override
  String get purposeLifeFooter =>
      'Kies wat je wilt, en de kaarten erover verschijnen hier.';

  @override
  String get purposeSpotTrick => 'Vind de truc';

  @override
  String get purposeSpotTrickLine => 'Welke vraag zou hem doorzien?';

  @override
  String get purposePlayed => 'Wat je vandaag speelde';

  @override
  String get purposePlayedOff => 'punten ernaast, gemiddeld';

  @override
  String get purposePlayedTricks => 'trucs doorzien';

  @override
  String get purposePlayedAnswered => 'beantwoord op een plank';

  @override
  String get purposePlayedFooter =>
      'Antwoorden op een plank tellen mee in ‘Je reis’, net als die van Vandaag.';

  @override
  String purposeOf(int n, int of) {
    return '$n van $of';
  }

  @override
  String purposeSetRead(int n, int of) {
    return '$n van $of gelezen';
  }

  @override
  String purposeSetDone(int n) {
    return 'Alle $n gelezen. Als de plank terugkomt, komen er nieuwe bij.';
  }

  @override
  String get purposeComplete => 'Compleet';

  @override
  String get purposeStampsFooter =>
      'Elke kaart die je leest, voegt zijn zegel toe.';

  @override
  String get purposeSets => 'Je sets';

  @override
  String get purposeSetsLine =>
      'Lezen telt. Je hoeft niet te antwoorden om een set te vullen.';

  @override
  String get purposeTomorrow => 'Morgen op de planken';

  @override
  String get purposeTomorrowLine =>
      'De planken wisselen elke dag. Deze komen hierna';

  @override
  String get purposeEnd => 'Dit is het einde van Ontdek';

  @override
  String get purposeEndLine => 'Tot morgen';

  @override
  String get betsRangeTitle => 'Zet in op een bereik';

  @override
  String get betsRangeLine =>
      'Hoe smaller, hoe meer het oplevert, als je gelijk hebt';

  @override
  String betsRangeWidth(int w, int pts) {
    return '±$w · $pts pt';
  }

  @override
  String get betsBet => 'Inzetten';

  @override
  String betsInRange(int pts, String said) {
    return 'Raak: +$pts punten. Het is $said.';
  }

  @override
  String betsMissedRange(String said) {
    return 'Mis: het is $said.';
  }

  @override
  String get betsYourGuess => 'Jouw schatting';

  @override
  String get betsAnsweredAlready => 'Al beantwoord';

  @override
  String get betsOpenCard => 'Open de kaart';

  @override
  String betsWalletSays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n punten vandaag',
      one: 'Nog 1 punt vandaag',
    );
    return '$_temp0';
  }

  @override
  String get betsSlipTitle => 'Je wedbriefje';

  @override
  String betsSlipToday(String points) {
    return '$points vandaag';
  }

  @override
  String get betsSlipEmpty =>
      'Nog geen weddenschappen. Elke inzet komt hier te staan.';

  @override
  String get betsSlipTipTwice =>
      'Ga smal als je zeker bent: het levert twee keer zoveel op.';

  @override
  String get betsSlipTipThrice =>
      'Ga smal als je zeker bent: het levert drie keer zoveel op.';

  @override
  String betsSlipTipTimes(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: 'Ga smal als je zeker bent: het levert $times keer zoveel op.',
    );
    return '$_temp0';
  }

  @override
  String betsSlipNarrow(int right, int n) {
    return 'Smalle inzetten raak: $right van de $n.';
  }

  @override
  String betsSlipSure(int right, int n, int pct) {
    return '$right van de $n goed, gemiddeld $pct% zeker.';
  }

  @override
  String get betsRight => 'Goed';

  @override
  String get betsWrong => 'Fout';

  @override
  String betsOneIn(String n) {
    return '1 op $n';
  }

  @override
  String get betsOneInLabel => '1 op';

  @override
  String betsScore(int right, int steps) {
    return '$right van de $steps';
  }

  @override
  String betsScoreSentence(int right, int steps) {
    return 'Je had er $right van de $steps goed.';
  }

  @override
  String get betsStakeTitle => 'Plaats je inzet';

  @override
  String betsStakeLine(int points) {
    return '$points punten per dag. Win je, dan verdubbel je je inzet';
  }

  @override
  String get betsStakeLabel => 'Inzet';

  @override
  String betsBetN(int n) {
    return '$n inzetten';
  }

  @override
  String get betsPickFirst => 'Kies er eerst een';

  @override
  String get betsNotEnough => 'Niet genoeg punten';

  @override
  String betsWin(int n) {
    return 'Je wint $n.';
  }

  @override
  String betsLose(int n) {
    return 'Je verliest $n.';
  }

  @override
  String betsYouWereSure(int pct) {
    return 'Je was $pct% zeker.';
  }

  @override
  String get betsFriendTitle => 'Wed met een vriend';

  @override
  String get betsFriendLine =>
      'Stuur een vraag en vergelijk daarna jullie schattingen';

  @override
  String get betsFriendNote =>
      'Jouw schatting blijft op je telefoon. De kaart gaat met het antwoord mee, dus vraag eerst naar die van hen.';

  @override
  String betsFriendNoteSaid(String said) {
    return 'Jij zei $said. De kaart gaat met het antwoord mee, dus vraag eerst naar hun schatting.';
  }

  @override
  String get betsFriendSend => 'Stuur naar een vriend';

  @override
  String get betsFriendCopy => 'Kopieer de vraag';

  @override
  String get betsFriendCopied => 'Vraag gekopieerd';

  @override
  String get betsFriendAsk => 'Wat zeg jij?';

  @override
  String get betsNumberTitle => 'Jouw getal';

  @override
  String get betsNumberLine =>
      'Stel het in, zet het vast, zie hoe ver je ernaast zat';

  @override
  String get betsLock => 'Bevestigen';

  @override
  String get betsSpotOn => 'Precies goed.';

  @override
  String betsCloseEnough(String by) {
    return 'Dichtbij genoeg: $by ernaast.';
  }

  @override
  String betsOffBy(String by) {
    return '$by ernaast.';
  }

  @override
  String get betsYou => 'jij';

  @override
  String get betsAnswer => 'antwoord';

  @override
  String get betsBiggerTitle => 'Wat is groter?';

  @override
  String get betsBiggerLine =>
      'Twee getallen die je kunt uitrekenen. Tik op het grootste';

  @override
  String get betsTapIfBigger => 'Tik als groter';

  @override
  String get betsBiggerGotIt => 'Groter · goed';

  @override
  String get betsBigger => 'Groter';

  @override
  String get betsYourPick => 'Jouw keuze';

  @override
  String get betsOr => 'of';

  @override
  String get betsBiggerFoot =>
      'Elk getal is het antwoord op een kaart. Na je keuze open je met een tik de kaart.';

  @override
  String betsBiggerScore(int right, int n) {
    return '$right van de $n goed.';
  }

  @override
  String get betsCloserTitle => 'Steeds dichterbij';

  @override
  String betsCloserLine(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Twee stappen van meer of minder om het getal in te sluiten',
      '3': 'Drie stappen van meer of minder om het getal in te sluiten',
      '4': 'Vier stappen van meer of minder om het getal in te sluiten',
      '5': 'Vijf stappen van meer of minder om het getal in te sluiten',
      'other': '$steps stappen van meer of minder om het getal in te sluiten',
    });
    return '$_temp0';
  }

  @override
  String betsCloserStart(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Twee stappen om het in te sluiten.',
      '3': 'Drie stappen om het in te sluiten.',
      '4': 'Vier stappen om het in te sluiten.',
      '5': 'Vijf stappen om het in te sluiten.',
      'other': '$steps stappen om het in te sluiten.',
    });
    return '$_temp0';
  }

  @override
  String betsMoreOrLess(String v) {
    return 'Meer of minder dan $v?';
  }

  @override
  String betsStepOf(int at, int of) {
    return 'Stap $at van $of';
  }

  @override
  String get betsMore => 'Meer';

  @override
  String get betsLess => 'Minder';

  @override
  String betsCloserYesMore(String v) {
    return 'Goed: het is meer dan $v.';
  }

  @override
  String betsCloserYesLess(String v) {
    return 'Goed: het is minder dan $v.';
  }

  @override
  String betsCloserNoMore(String v) {
    return 'Fout: het is meer dan $v.';
  }

  @override
  String betsCloserNoLess(String v) {
    return 'Fout: het is minder dan $v.';
  }

  @override
  String betsCloserExact(String said) {
    return 'Het is precies $said.';
  }

  @override
  String betsCloserDone(String said, int right, int steps) {
    return 'Het is $said. Je had er $right van de $steps goed.';
  }

  @override
  String get betsMagnitudeTitle => 'Ordes van grootte';

  @override
  String get betsMagnitudeLine =>
      'Tien, duizend of een miljoen? Kies de grootte';

  @override
  String get betsMagnitudeRight => 'Juiste orde van grootte.';

  @override
  String betsMagnitudeOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ordes van grootte ernaast.',
      one: '1 orde van grootte ernaast.',
    );
    return '$_temp0';
  }

  @override
  String get betsDayTitle => 'De gok van de dag';

  @override
  String get betsDayLine =>
      'Bevestig je schatting en zie hoe ver je ernaast zat';

  @override
  String get betsDayTag => 'Gok van de dag';

  @override
  String get betsDayTagSame => 'Gok van de dag · voor iedereen dezelfde';

  @override
  String get betsLockIn => 'Bevestigen';

  @override
  String betsItIs(String said) {
    return 'Het is $said.';
  }

  @override
  String betsPointsOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Je zat er $n procentpunten naast.',
      one: 'Je zat er 1 procentpunt naast.',
      zero: 'Precies goed.',
    );
    return '$_temp0';
  }

  @override
  String screensQuoted(String text) {
    return '‘$text’';
  }

  @override
  String get screensExpertTitle => 'Denk als een expert';

  @override
  String get screensExpertLine =>
      'De vraag die elk van hen altijd stelt, en de kaarten waarbij die telt';

  @override
  String get screensExpertStatistician => 'Statisticus';

  @override
  String get screensExpertStatisticianAs => 'Denk als een statisticus';

  @override
  String get screensExpertStatisticianAsks =>
      'Vergeleken met wat, en van hoeveel?';

  @override
  String get screensExpertEconomist => 'Econoom';

  @override
  String get screensExpertEconomistAs => 'Denk als een econoom';

  @override
  String get screensExpertEconomistAsks =>
      'Wie betaalt, en wat geeft die ervoor op?';

  @override
  String get screensExpertHistorian => 'Historicus';

  @override
  String get screensExpertHistorianAs => 'Denk als een historicus';

  @override
  String get screensExpertHistorianAsks => 'Wat wist men toen?';

  @override
  String get screensExpertDoctor => 'Arts';

  @override
  String get screensExpertDoctorAs => 'Denk als een arts';

  @override
  String get screensExpertDoctorAsks =>
      'Hoe vaak komt het voor, en wat kan het nog meer zijn?';

  @override
  String get screensExpertScientist => 'Wetenschapper';

  @override
  String get screensExpertScientistAs => 'Denk als een wetenschapper';

  @override
  String get screensExpertScientistAsks =>
      'Hoe zouden we weten dat het niet klopt?';

  @override
  String get screensDotsTitle => 'Verbind de stippen';

  @override
  String get screensDotsLine => 'Kies een vak en zie waar het de andere raakt';

  @override
  String screensDotsMeets(int subjects, int cards) {
    String _temp0 = intl.Intl.pluralLogic(
      subjects,
      locale: localeName,
      other: 'Raakt $subjects vakken',
      one: 'Raakt 1 vak',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'in $cards kaarten',
      one: 'in 1 kaart',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get screensDotsWhere => 'Waar ze elkaar raken';

  @override
  String get screensDotsWhereLine => 'Eén vraag, twee manieren van kijken';

  @override
  String get screensAskTitle => 'Wat wil je begrijpen?';

  @override
  String get screensAskHint => 'Vraag wat je wilt, of typ een woord';

  @override
  String get screensAskTry => 'Probeer';

  @override
  String get screensAskClear => 'Vraag wissen';

  @override
  String screensAskFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten geven antwoord',
      one: '1 kaart geeft antwoord',
    );
    return '$_temp0';
  }

  @override
  String get screensAskNone => 'Nog geen kaart hierover';

  @override
  String get screensAskNoneLine =>
      'Bewaar de vraag. Zodra een kaart antwoord geeft, staat die hier, onder de vraag.';

  @override
  String get screensAskKeep => 'Vraag bewaren';

  @override
  String get screensAskKept => 'Bewaard';

  @override
  String get screensAskedTitle => 'Jouw vragen';

  @override
  String get screensAskedLine => 'En de kaarten die antwoord gaven';

  @override
  String get screensAskedAnswered => 'Beantwoord';

  @override
  String get screensAskedWaiting =>
      'Nog geen kaart geeft antwoord. Zodra er een is, staat die hier.';

  @override
  String get screensAskedForget => 'Deze vraag vergeten';

  @override
  String get screensAskedForgotten => 'Vraag vergeten';

  @override
  String get screensWhyTitle => 'Blijf vragen waarom';

  @override
  String get screensWhyLine => 'Elk antwoord roept de volgende vraag op';

  @override
  String get screensWhyAsk => 'Waarom?';

  @override
  String screensWhyBottom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n waaroms diep.',
      one: '1 waarom diep.',
    );
    return '$_temp0 Dieper gaat deze niet.';
  }

  @override
  String get screensWhyAgain => 'Opnieuw beginnen';

  @override
  String get screensWhyHoles => 'Meer konijnenholen';

  @override
  String get screensWhyHolesLine => 'Elk gaat een paar waaroms diep';

  @override
  String screensWhyCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n waaroms',
      one: '1 waarom',
    );
    return '$_temp0';
  }

  @override
  String get screensWhyDeeper => 'Dieper graven';

  @override
  String screensWhySource(String source) {
    return 'Bron: $source';
  }

  @override
  String screensWhyDepth(int at, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      at,
      locale: localeName,
      other: '$at waaroms',
      one: '1 waarom',
    );
    return '$_temp0 van $of';
  }

  @override
  String get screensTimeTitle => 'Door de tijd';

  @override
  String get screensTimeLine =>
      'Eén tijdperk tegelijk, tot dit jaar. Sleep om te reizen';

  @override
  String get screensTimeCaption =>
      'Jaren geleden. Elk streepje is tien keer verder terug.';

  @override
  String get screensTimeNow => 'Nu';

  @override
  String get screensTimeEarlier => 'Verder terug';

  @override
  String get screensTimeLater => 'Dichter bij nu';

  @override
  String get screensEraAncient => 'De oudheid';

  @override
  String get screensEraAncientWhen => 'Vóór 500';

  @override
  String get screensEraMedieval => 'De middeleeuwen';

  @override
  String get screensEraMedievalWhen => '500 tot 1500';

  @override
  String get screensEraEarlyModern => 'De vroegmoderne tijd';

  @override
  String get screensEraEarlyModernWhen => '1500 tot 1800';

  @override
  String get screensEraNineteenth => 'De negentiende eeuw';

  @override
  String get screensEraNineteenthWhen => '1800 tot 1900';

  @override
  String get screensEraTwentieth => 'De vorige eeuw';

  @override
  String get screensEraTwentiethWhen => '1900 tot 2000';

  @override
  String get screensEraRecent => 'Deze eeuw';

  @override
  String get screensEraRecentWhen => 'Sinds 2000';

  @override
  String get screensMindTitle => 'Verander van mening';

  @override
  String get screensMindLine =>
      'Zeg waar je staat voor je leest, en daarna nog eens';

  @override
  String get screensMindClaim => 'Bewering';

  @override
  String get screensMindBefore => 'Voor je leest';

  @override
  String get screensMindTap => 'Tik waar je staat';

  @override
  String get screensMindKnow => 'Wat we weten';

  @override
  String get screensMindNow => 'En nu?';

  @override
  String get screensMindAgain => 'Tik nog eens';

  @override
  String screensMindLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '0': 'Helemaal oneens',
      '1': 'Oneens',
      '2': 'Weet niet',
      '3': 'Eens',
      'other': 'Helemaal eens',
    });
    return '$_temp0';
  }

  @override
  String screensMindToward(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Je schoof $n stappen op naar het bewijs.',
      one: 'Je schoof 1 stap op naar het bewijs.',
    );
    return '$_temp0';
  }

  @override
  String get screensMindSame =>
      'Zelfde als eerst. Eén kaart is maar één kaart.';

  @override
  String get screensMindAlready =>
      'Je stond al aan de kant van het bewijs voor je het las.';

  @override
  String get screensMindAway =>
      'Je schoof weg van het bewijs. Lees de kaart nog eens.';

  @override
  String get screensMindFirst =>
      'Zeg eerst waar je staat. Eén tik, voor je leest.';

  @override
  String screensMindChanged(int changed, int total) {
    return 'Je veranderde van mening bij $changed van de $total.';
  }

  @override
  String get screensMindFoot =>
      'Een veranderde mening is een kaart die haar werk deed.';

  @override
  String get screensSayTitle => 'Zeg het vanavond';

  @override
  String get screensSayLine =>
      'Eén zin voor aan tafel. Tik zodra je hem gezegd hebt';

  @override
  String get screensSayTonight => 'De zin van vanavond';

  @override
  String get screensSaySaid => 'Ik heb het gezegd';

  @override
  String get screensSayDone => 'Gezegd';

  @override
  String screensSayWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Je zei deze week $n zinnen.',
      one: 'Je zei deze week 1 zin.',
      zero: 'Deze week nog niets gezegd.',
    );
    return '$_temp0';
  }

  @override
  String get screensSayCounts =>
      'Elke zin die je zegt, telt ook mee voor de Top van de week.';

  @override
  String get screensFrontName => 'The Astute';

  @override
  String get screensFrontEdition => 'Editie van vandaag';

  @override
  String get screensFrontSame => 'Voor iedereen hetzelfde';

  @override
  String get screensFrontLead => 'Opening';

  @override
  String get screensFrontNumbers => 'In cijfers';

  @override
  String get screensFrontCorrections => 'Rectificaties';

  @override
  String get screensFrontPuzzle => 'De puzzel van de dag';

  @override
  String get screensFrontEnd => 'Dat was de editie van vandaag';

  @override
  String get screensFrontTomorrow => 'Die van morgen verschijnt \'s ochtends';

  @override
  String exploreDayRead(int read, int of) {
    return 'Vandaag: $read van $of gelezen';
  }

  @override
  String exploreDayLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'nog $n',
      one: 'nog 1',
    );
    return '$_temp0';
  }

  @override
  String get exploreDayDone => 'alles gelezen';

  @override
  String get exploreDayOpen => 'Naar de kaarten van vandaag';

  @override
  String get exploreGameNone =>
      'Hier valt nu niets te spelen. Kom morgen terug.';

  @override
  String get challengesTitle => 'Uitdagingen';

  @override
  String get challengesLine =>
      'Korte oefeningen in oordeel en schatting, elk een paar minuten.';

  @override
  String challengesPage(int n, int of) {
    return 'Pagina $n van $of';
  }

  @override
  String get gamePlay => 'Beginnen';

  @override
  String get sixtyRules =>
      'Acht beweringen, waar of niet waar, in één minuut. Het meet hoe goed je onder tijdsdruk oordeelt, en zo beoordelen we het meeste wat we lezen.';

  @override
  String get sixtyReview => 'De acht beweringen';

  @override
  String get gameRight => 'Goed';

  @override
  String get gameWrong => 'Fout';

  @override
  String get gameUnanswered => 'Geen antwoord';

  @override
  String get gameNext => 'Volgende uitdaging';

  @override
  String sixtyShareHead(String date) {
    return 'Astute · Zestig seconden · $date';
  }

  @override
  String sixtyShareScore(int n, int of, int s) {
    return '$n van $of goed · $s s';
  }

  @override
  String sixtySecondsLeftLabel(int s) {
    String _temp0 = intl.Intl.pluralLogic(
      s,
      locale: localeName,
      other: 'Nog $s seconden',
      one: 'Nog 1 seconde',
    );
    return '$_temp0';
  }

  @override
  String get gameReview => 'De kaarten';

  @override
  String get gameTomorrow => 'Morgen een nieuwe ronde';

  @override
  String get gameContinue => 'Verder';

  @override
  String gameShareHead(String game, String date) {
    return 'Astute · $game · $date';
  }

  @override
  String gameShareScore(int n, int of) {
    return '$n van $of goed';
  }

  @override
  String gameCardsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten vandaag',
      one: '1 kaart vandaag',
    );
    return '$_temp0';
  }

  @override
  String get gameAllRight => 'Allemaal goed.';

  @override
  String gamePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punten',
      one: '1 punt',
    );
    return '$_temp0';
  }

  @override
  String get gameSeeResult => 'Bekijk hoe het ging';

  @override
  String get gameNextCard => 'Volgende';

  @override
  String get spotOnce => 'Eén keuze per dag';

  @override
  String get spotGotIt => 'Je hebt de onware gevonden.';

  @override
  String get spotMissedIt => 'Die niet: die is waar.';

  @override
  String get tfRules =>
      'Beweringen waar de meeste mensen naast zitten. Zeg waar of niet waar en lees dan waarom. Het meet je oordeel: onderscheiden wat klopt van wat alleen voor de hand lijkt te liggen.';

  @override
  String get inOrderTitle => 'Op volgorde';

  @override
  String get inOrderRules =>
      'Vier momenten uit de kaarten, zonder jaartal, te zetten in de volgorde waarin ze gebeurden. Het meet je gevoel voor chronologie, de eerste toets van elke verklaring: een oorzaak komt vóór haar gevolg.';

  @override
  String get inOrderFirst => 'Tik op het moment dat het eerst kwam.';

  @override
  String get inOrderNext => 'Nu het moment dat daarna kwam.';

  @override
  String get inOrderReady => 'Alles geplaatst.';

  @override
  String get inOrderCheck => 'Volgorde nakijken';

  @override
  String inOrderPlaced(int n) {
    return 'Op plek $n';
  }

  @override
  String inOrderYours(int n) {
    return 'Jouw plek: $n';
  }

  @override
  String get inOrderPerfect => 'Alles op de goede plek.';

  @override
  String get timeGap => 'een ontbrekend jaartal';

  @override
  String get whatYearTitle => 'Welk jaar?';

  @override
  String get whatYearRules =>
      'Drie momenten, zonder jaartal. Stel van elk het jaar in: hoe dichterbij, hoe meer punten, tot tien. Het meet je gevoel voor wanneer dingen gebeurden.';

  @override
  String whatYearPoints(int n, int of) {
    return '$n van $of punten';
  }

  @override
  String get whatYearPerfect => 'Elk jaartal precies goed.';

  @override
  String whatYearOffInAll(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In totaal $n jaar ernaast.',
      one: 'In totaal 1 jaar ernaast.',
    );
    return '$_temp0';
  }

  @override
  String whatYearSaid(String guess, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Jij zei $guess · $points punten',
      one: 'Jij zei $guess · 1 punt',
    );
    return '$_temp0';
  }

  @override
  String whatYearOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jaar ernaast',
      one: '1 jaar ernaast',
    );
    return '$_temp0';
  }

  @override
  String whatYearEarlier(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jaar eerder',
      one: '1 jaar eerder',
    );
    return '$_temp0';
  }

  @override
  String whatYearLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jaar later',
      one: '1 jaar later',
    );
    return '$_temp0';
  }

  @override
  String get whatYearDial => 'Jaar';

  @override
  String get beforeAfterTitle => 'Ervoor of erna?';

  @override
  String get beforeAfterRules =>
      'Zes momenten, na elkaar. Zeg of elk vóór of na het moment erboven gebeurde. Het meet je gevoel voor volgorde.';

  @override
  String get beforeAfterBefore => 'Ervoor';

  @override
  String get beforeAfterAfter => 'Erna';

  @override
  String beforeAfterAsk(String year) {
    return 'Voor of na $year?';
  }

  @override
  String beforeAfterSaidBefore(String year) {
    return 'Jij zei: vóór $year';
  }

  @override
  String beforeAfterSaidAfter(String year) {
    return 'Jij zei: na $year';
  }

  @override
  String get beforeAfterStart => 'Hier begon de reeks';

  @override
  String get beforeAfterPerfect => 'Geen enkele ernaast.';

  @override
  String biggerPairsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n paren vandaag',
      one: '1 paar vandaag',
    );
    return '$_temp0';
  }

  @override
  String get sixtySkill => 'Intuïtie';

  @override
  String get spotSkill => 'Onderscheid';

  @override
  String get tfSkill => 'Oordeel';

  @override
  String get biggerSkill => 'Verhouding';

  @override
  String get closerSkill => 'Schatting';

  @override
  String get magnitudeSkill => 'Schaal';

  @override
  String get rangeSkill => 'Kalibratie';

  @override
  String get stakeSkill => 'Overtuiging';

  @override
  String get numberSkill => 'Precisie';

  @override
  String get inOrderSkill => 'Chronologie';

  @override
  String get whatYearSkill => 'Datering';

  @override
  String get beforeAfterSkill => 'Volgorde';

  @override
  String get sixtyAsks => 'Acht beweringen tegen de klok.';

  @override
  String get spotAsks => 'Vier beweringen, één is niet waar.';

  @override
  String get tfAsks => 'Beweringen waarover bijna iedereen zich vergist.';

  @override
  String get biggerAsks => 'Twee getallen. Welk is groter?';

  @override
  String get closerAsks => 'Stap voor stap naar een getal toe.';

  @override
  String get magnitudeAsks => 'Vind de juiste macht van tien.';

  @override
  String get rangeAsks => 'Een bereik, net breed genoeg.';

  @override
  String get stakeAsks => 'Zet punten in naar je zekerheid.';

  @override
  String get numberAsks => 'Kies één enkel getal.';

  @override
  String get inOrderAsks => 'Vier momenten, het vroegste eerst.';

  @override
  String get whatYearAsks => 'Plaats een moment in zijn jaar.';

  @override
  String get beforeAfterAsks => 'Elk moment tegenover het vorige.';

  @override
  String get challengeBest => 'Record';

  @override
  String get challengeToday => 'Vandaag';

  @override
  String get challengeAccuracy => 'Trefzekerheid';

  @override
  String get challengeTime => 'Tijd';

  @override
  String challengeSeconds(int s) {
    return '$s s';
  }

  @override
  String get challengePersonalBest => 'Persoonlijk record';

  @override
  String challengeAboveChance(int n, int of) {
    return 'Beter dan toeval: gokken levert gemiddeld $n van $of op.';
  }

  @override
  String challengeAtChance(int n, int of) {
    return 'Gelijk aan toeval: gokken levert gemiddeld $n van $of op.';
  }

  @override
  String challengeBelowChance(int n, int of) {
    return 'Slechter dan toeval: gokken levert gemiddeld $n van $of op.';
  }

  @override
  String sixtyUnanswered(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'De tijd was op met $n beweringen onbeantwoord.',
      one: 'De tijd was op met één bewering onbeantwoord.',
    );
    return '$_temp0';
  }

  @override
  String get challengeAgain => 'Nog een ronde';

  @override
  String get spotRules =>
      'Vier beweringen: drie zijn waar en één is niet waar. Vind de onware. Het meet hoe goed je een gefundeerde bewering onderscheidt van een die alleen maar goed klinkt.';

  @override
  String get spotAsk => 'Tik op de bewering die volgens jou niet waar is.';

  @override
  String get biggerRules =>
      'Twee getallen, elk het antwoord op de vraag van een kaart. Tik op de kaart waarvan je denkt dat het antwoord groter is. Het meet je gevoel voor verhoudingen.';

  @override
  String get biggerAsk => 'Tik op de kaart met het grotere antwoord.';

  @override
  String biggerRight(String big, String small) {
    return 'Goed: $big is meer dan $small.';
  }

  @override
  String biggerWrong(String big, String small) {
    return 'Fout: $big is meer dan $small.';
  }

  @override
  String get closerRules =>
      'Kom stap voor stap dichter bij een percentage: zeg elke keer of het boven of onder het midden ligt van wat overblijft. Het meet je schattingsvermogen.';

  @override
  String closerDoneSteps(String said, int right, int steps) {
    return 'Het is $said: $right van de $steps stappen goed.';
  }

  @override
  String closerExactSteps(String said, int right, int steps) {
    return 'Het is precies $said: $right van de $steps stappen goed.';
  }

  @override
  String closerStepsRight(int right, int steps) {
    return '$right van de $steps stappen goed.';
  }

  @override
  String get magnitudeRules =>
      'Tien, duizend of een miljoen? Kies de macht van tien die het dichtst bij het antwoord ligt. Het meet je gevoel voor schaal, dat meer telt dan de precieze cijfers.';

  @override
  String get rangeRules =>
      'Zet je schatting en dan een bereik eromheen: hoe smaller, hoe meer het oplevert als het antwoord erin valt. Het meet je kalibratie: weten hoeveel je weet.';

  @override
  String rangeOption(int w, int pts) {
    return '±$w · levert $pts';
  }

  @override
  String rangeIn(String said, int pts) {
    String _temp0 = intl.Intl.pluralLogic(
      pts,
      locale: localeName,
      other: 'Het is $said: binnen je bereik, +$pts punten.',
      one: 'Het is $said: binnen je bereik, +1 punt.',
    );
    return '$_temp0';
  }

  @override
  String rangeOut(String said) {
    return 'Het is $said: buiten je bereik.';
  }

  @override
  String stakeRules(int points) {
    return 'Kies een antwoord en zet er punten op in, van $points per dag: goed, dan verdubbelt je inzet; fout, dan ben je hem kwijt. Het meet je overtuiging: inzetten op wat je weet, en alleen daarop.';
  }

  @override
  String stakeWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Goed: je wint $n punten.',
      one: 'Goed: je wint 1 punt.',
    );
    return '$_temp0';
  }

  @override
  String stakeLost(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Fout: je verliest $n punten.',
      one: 'Fout: je verliest 1 punt.',
    );
    return '$_temp0';
  }

  @override
  String get numberRules =>
      'Stel met de knoppen één getal in en zet het vast. Het meet je precisie: hoe dichtbij je komt als je je op één getal moet vastleggen.';

  @override
  String tfRightIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Goed: het is waar.',
      'other': 'Goed: het is niet waar.',
    });
    return '$_temp0';
  }

  @override
  String tfWrongIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Fout: het is waar.',
      'other': 'Fout: het is niet waar.',
    });
    return '$_temp0';
  }

  @override
  String inOrderTold(int n, int of) {
    return '$n van de $of op de goede plek.';
  }

  @override
  String get whatYearYours => 'Jouw jaar';

  @override
  String get whatYearExactly => 'Precies het jaar';

  @override
  String beforeAfterRight(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Goed: het was $year, vóór $above.',
      'other': 'Goed: het was $year, na $above.',
    });
    return '$_temp0';
  }

  @override
  String beforeAfterWrong(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Fout: het was $year, vóór $above.',
      'other': 'Fout: het was $year, na $above.',
    });
    return '$_temp0';
  }

  @override
  String get challengeAnswer => 'Antwoord';

  @override
  String get challengeYouSaid => 'Jij zei';

  @override
  String get challengePoints => 'Punten';

  @override
  String get challengeThisRound => 'Deze ronde';

  @override
  String get challengeLeftToday => 'Over vandaag';

  @override
  String exploreSubjectLevel(String subject, int n) {
    return '$subject, niveau $n';
  }

  @override
  String exploreBecauseSaved(String question) {
    return 'Omdat je ‘$question’ bewaarde';
  }

  @override
  String get todaySeeAgain => 'Opnieuw zien';

  @override
  String get todaySeeAgainHint =>
      'De kaarten van vandaag opnieuw, op volle grootte, vanaf de eerste';

  @override
  String get yourFiveFromToday => 'Jouw vijf van vandaag';

  @override
  String get dayMomentTitle => 'Dag voltooid.';

  @override
  String get dayMomentLater => 'Later';

  @override
  String get yourDayCard => 'Jouw dag';

  @override
  String get tuneTitle => 'Stel je mix af';

  @override
  String get tuneEntryLine => 'Hoeveel van elk vak, en welke delen ervan';

  @override
  String get tuneLearned =>
      'Al bijgesteld door de kaarten die je leuk vond en weggooide. Schuif om het te veranderen.';

  @override
  String get tuneFresh => 'Schuif een vak om er meer of minder van te zien.';

  @override
  String get tuneHowMuch => 'Hoeveel van elk';

  @override
  String get tuneInsideLine =>
      'De delen die je het leukst vond staan vooraan. Tik er een aan om hem over te slaan, houd hem vast om erin te kijken.';

  @override
  String get tuneSave => 'Opslaan';

  @override
  String get tuneHoldHint =>
      'Houd een genre vast om de kleinere onderwerpen erin te openen';

  @override
  String get shareDayTitle => 'Deel je dag';

  @override
  String get shareDayRead => 'Vijf kaarten, gelezen';

  @override
  String get shareDayTurn => 'Vijf kaarten per dag. Jouw beurt.';

  @override
  String shareDaySure(int n) {
    return '$n% zeker';
  }

  @override
  String get shareDayHeadline => 'De vijf van vandaag';

  @override
  String get shareFormatCover => 'Omslag';

  @override
  String get shareFormatList => 'Lijst';

  @override
  String get shareFormatStory => 'Verhaal';

  @override
  String crowdGotRight(int n) {
    return '$n% van de lezers had het goed';
  }

  @override
  String crowdGotWrong(int n) {
    return 'Ook $n% van de lezers had het fout';
  }

  @override
  String get challengeFriend => 'Daag een vriend uit';

  @override
  String get challengeLine => 'Weet jij deze?';

  @override
  String pathFree(int n) {
    return '$n gratis';
  }

  @override
  String pathMoreTitle(int n) {
    return 'Nog $n in deze cursus.';
  }

  @override
  String get pathMoreLine =>
      'Elke cursus helemaal, van de makkelijkste kaart tot de moeilijkste, en elke week een nieuwe rij.';

  @override
  String get pathMoreGo => 'Lees de hele cursus';

  @override
  String get paywallPathsTitle => 'Elke cursus, helemaal.';

  @override
  String get paywallPathsMark => 'helemaal.';

  @override
  String get paywallPathsLine =>
      'Je eerste cursus is gratis, helemaal. Met Astute+ allemaal.';

  @override
  String get widgetAskTitle => 'De eerste kaart van morgen, op je beginscherm.';

  @override
  String get widgetAskLine =>
      'Elke ochtend een nieuwe kaart zonder de app te openen, met je reeks ernaast.';

  @override
  String get widgetAskStepHold =>
      'Houd een lege plek op je beginscherm ingedrukt.';

  @override
  String get widgetAskStepAppleAdd =>
      'Tik op Wijzig en dan op Voeg widget toe.';

  @override
  String get widgetAskStepApplePick =>
      'Zoek Astute, kies een formaat en tik op Voeg widget toe.';

  @override
  String get widgetAskStepAndroidAdd => 'Tik op Widgets.';

  @override
  String get widgetAskStepAndroidPick =>
      'Zoek Astute, houd een widget vast en sleep hem naar zijn plek.';

  @override
  String get widgetAskLockScreen =>
      'Ook op het toegangsscherm: houd het ingedrukt en tik op Pas aan.';

  @override
  String get widgetAskPin => 'Zet op beginscherm';

  @override
  String get widgetAskGotIt => 'Begrepen';

  @override
  String get widgetAskNotNow => 'Niet nu';

  @override
  String pathCardOf(int n, int total) {
    return 'Kaart $n van $total';
  }

  @override
  String get pathDoorNext => 'Volgende in de cursus';

  @override
  String get shareSendCard => 'Stuur de kaart';

  @override
  String get shareAsImage => 'Als afbeelding';

  @override
  String get shareCopyLink => 'Link kopiëren';

  @override
  String get shareTargetMessages => 'Berichten';

  @override
  String get shareCopied => 'Gekopieerd';

  @override
  String get shareAnswerNote =>
      'Je vriend ziet eerst de vraag. Het antwoord is één tik verder, op de pagina van de kaart.';

  @override
  String get shareWhichSide => 'Aan welke kant sta jij?';

  @override
  String get rereadRight => 'De eerste keer had je het goed.';

  @override
  String get rereadWrong => 'De eerste keer had je het mis.';

  @override
  String betsDayShareLine(int off) {
    String _temp0 = intl.Intl.pluralLogic(
      off,
      locale: localeName,
      other: '$off punten ernaast',
      one: '1 punt ernaast',
      zero: 'precies goed',
    );
    return 'De gok van de dag op Astute: $_temp0. Kun jij het beter?';
  }

  @override
  String get playTheCard => 'Speel de kaart';

  @override
  String get openTheCard => 'Open de kaart';

  @override
  String get perkPathsTitle => 'Elke cursus, helemaal';

  @override
  String get perkPathsLine =>
      'Je eerste cursus is gratis, helemaal. Met Astute+ allemaal.';

  @override
  String get journeyStrongest => 'Sterkst';

  @override
  String get journeyMostMissed => 'Vaakst gemist';

  @override
  String journeyRightShare(String pct) {
    return '$pct goed';
  }

  @override
  String get journeyChangedMind => 'Van mening veranderd';

  @override
  String get journeyNewToYou => 'Nieuw voor jou';

  @override
  String journeyReactedOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'van $n kaarten die het vroegen',
      one: 'van 1 kaart die het vroeg',
    );
    return '$_temp0';
  }

  @override
  String journeyKnewAlready(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wist je al',
      one: '1 wist je al',
    );
    return '$_temp0';
  }

  @override
  String get storyLabTitle => 'Jouw reis, als verhaal';

  @override
  String get storyLabNote => 'Nieuwe versie · op proef, alleen TestFlight';

  @override
  String get storyChapterWeek => 'Deze week';

  @override
  String get storyChapterWhere => 'Waar je staat';

  @override
  String get storyChapterReason => 'Hoe je redeneert';

  @override
  String get storyChapterPractice => 'Oefen';

  @override
  String get storyChapterStory => 'Jouw verhaal';

  @override
  String get journeyChapterKnow => 'Wat je weet';

  @override
  String get journeyChapterHabits => 'Je gewoontes';

  @override
  String get journeyChapterCoach => 'Een notitie over jou';

  @override
  String get coachTeaser =>
      'Hoe je deze week redeneert, door AI opgeschreven als jij erom vraagt: wat goed ging, op welke valkuil je moet letten, wat je hierna probeert.';

  @override
  String get coachRead => 'Lees de notitie van deze week';

  @override
  String storyHeadlineSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Bij de antwoorden waar je zeker van was, had je $n op de 10 keer gelijk.',
      one: 'Bij de antwoorden waar je zeker van was, had je 1 op de 10 keer gelijk.',
    );
    return '$_temp0';
  }

  @override
  String get storyBetter => 'Beter dan vorige week.';

  @override
  String get storyWorse => 'Iets minder dan vorige week.';

  @override
  String storyHeadlineStreak(int n) {
    return '$n dagen op rij. Hou de draad vast.';
  }

  @override
  String storyHeadlineStrong(String subject, String pct) {
    return 'In $subject heb je in $pct van de gevallen gelijk.';
  }

  @override
  String storyHeadlineRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten gelezen. Hier begint de reis.',
      one: 'Eén kaart gelezen. Hier begint de reis.',
      zero: 'Je eerste kaart wacht.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadWeek(int n, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten gelezen',
      one: 'Eén kaart gelezen',
    );
    String _temp1 = intl.Intl.pluralLogic(
      week,
      locale: localeName,
      other: '$week deze week.',
      one: 'één deze week.',
      zero: 'deze week nog geen.',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String storyHeadlineReadAllWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten gelezen, allemaal deze week.',
      one: 'Tot nu toe één kaart gelezen.',
    );
    return '$_temp0';
  }

  @override
  String storySaidRight(String sure, String right) {
    return 'Jouw zekerheid: $sure. Je hebt in $right van de gevallen gelijk.';
  }

  @override
  String storySaidRightToGo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n antwoorden met hoe zeker, en het wordt gemeten.',
      one: 'Nog één antwoord met hoe zeker, en het wordt gemeten.',
    );
    return '$_temp0';
  }

  @override
  String storyOverconfident(String subject, int points) {
    return 'Waar je jezelf te veel vertrouwt: $subject, met $points punten.';
  }

  @override
  String get storyUnlock => 'Bekijk het met Astute+';

  @override
  String storyPracticeMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'De $n die je fout had terwijl je zeker was',
      one: 'Die ene die je fout had terwijl je zeker was',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeChanged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'De $n die je van mening deden veranderen',
      one: 'De kaart die je van mening deed veranderen',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeBlind(String subject) {
    return '5 nieuwe kaarten in $subject';
  }

  @override
  String get storyPracticeNone =>
      'Nog niets te oefenen: beantwoord een paar kaarten en het komt.';

  @override
  String get storyFirstCard => 'Eerste kaart';

  @override
  String storyReached(String level) {
    return 'Bereikt: $level';
  }

  @override
  String storyBestStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Beste reeks: $n dagen',
      one: 'Beste reeks: 1 dag',
    );
    return '$_temp0';
  }

  @override
  String storyCardsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten gelezen',
      one: '1 kaart gelezen',
    );
    return '$_temp0';
  }

  @override
  String get storyToday => 'Vandaag';

  @override
  String get storySeePath => 'Bekijk het pad';

  @override
  String exploreFreshCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nieuwe kaarten bovenaan',
      one: '1 nieuwe kaart bovenaan',
    );
    return '$_temp0';
  }

  @override
  String get exploreUpToDate => 'Je bent bij: voorlopig niets nieuws.';

  @override
  String get deeperTitle => 'Verdiepen';

  @override
  String get deeperSimple => 'Leg het simpel uit';

  @override
  String get deeperWhy => 'Waarom het ertoe doet';

  @override
  String get deeperSides => 'Beide kanten';

  @override
  String get deeperExample => 'Een voorbeeld uit het dagelijks leven';

  @override
  String get deeperQuiz => 'Test me met een nieuw geval';

  @override
  String get deeperQuizRight => 'Goed.';

  @override
  String get deeperQuizWrong => 'Niet helemaal.';

  @override
  String get mathsDailySolve => 'Los het op';

  @override
  String get mathsDailySolved => 'Opgelost';

  @override
  String get mathsDailyMissed => 'Deze keer niet';

  @override
  String get mathsDailyTomorrow => 'Morgen een nieuwe';

  @override
  String get mathsDailyAnother => 'Nog een zoals deze';

  @override
  String goalShelf(String goal) {
    return 'Handig voor: $goal';
  }

  @override
  String get goalDecide => 'Dagelijkse beslissingen';

  @override
  String get goalPeople => 'Mensen';

  @override
  String get goalBusiness => 'Werk en zaken';

  @override
  String get goalMoney => 'Geld en aankopen';

  @override
  String get goalHealth => 'Gezondheid';

  @override
  String get goalDecideLine =>
      'Keuzes, risico’s en kansen, zonder onderbuikgevoel.';

  @override
  String get goalNews => 'Nieuws en sociale media';

  @override
  String get goalNewsLine =>
      'Koppen, statistieken en posts: wat overeind blijft.';

  @override
  String get goalPeopleLine =>
      'Wie je wil overtuigen, en hoe je begrepen wordt.';

  @override
  String get goalBusinessLine =>
      'Onderhandelingen, prikkels en de cijfers achter een idee.';

  @override
  String get goalMoneyLine =>
      'Prijzen, aanbiedingen, rente: de valkuilen van een deal.';

  @override
  String get goalHealthLine => 'Diëten, kuren en studies: wat het bewijs zegt.';

  @override
  String mathsDailyStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dagen op rij',
      one: '1 dag op rij',
    );
    return '$_temp0';
  }

  @override
  String get deeperYourTake => 'Jouw idee, bekeken';

  @override
  String get deeperYourTakeHint => 'Schrijf wat je ervan vindt…';

  @override
  String get deeperAnalyse => 'Bekijk het';

  @override
  String get deeperAsk => 'Vraag iets over deze kaart';

  @override
  String get deeperAskHint => 'Je vraag…';

  @override
  String get deeperSend => 'Vragen';

  @override
  String get deeperSource => 'Bron';

  @override
  String get deeperOpenSource => 'Open het origineel';

  @override
  String get deeperAiNote => 'Beantwoord door AI: die kan zich vergissen.';

  @override
  String get deeperBusy => 'Even denken…';

  @override
  String get deeperTomorrow => 'Genoeg voor vandaag: morgen meer.';

  @override
  String get deeperTryAgain => 'Het kwam niet door. Probeer het zo opnieuw.';

  @override
  String get deeperUnavailable =>
      'Nu even niet beschikbaar. Probeer het later opnieuw.';

  @override
  String get deeperPaused =>
      'De antwoorden zijn voor vandaag gepauzeerd. Morgen zijn ze er weer.';

  @override
  String newsOutlets(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n media',
      one: '1 medium',
    );
    return '$_temp0';
  }

  @override
  String newsHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n u geleden',
      zero: 'Zojuist',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dagen geleden',
      one: 'Gisteren',
    );
    return '$_temp0';
  }

  @override
  String get newsWorld => 'Wereld';

  @override
  String get newsKeyPoints => 'De kern';

  @override
  String get newsBehind => 'Achter het nieuws';

  @override
  String get newsMeansForYou => 'Wat het voor jou betekent';

  @override
  String get newsMeans => 'Wat het betekent';

  @override
  String get newsHappenedBefore => 'Het gebeurde al eens';

  @override
  String get newsSources => 'Bronnen';

  @override
  String get newsMadeFrom =>
      'Door Astute geschreven uit deze berichten, en eraan getoetst.';

  @override
  String get newsWhyItMatters => 'Waarom het ertoe doet';

  @override
  String get deeperDeclined => 'Hierop kan ze geen antwoord geven.';

  @override
  String get deeperPlusOnly => 'Met Astute+';

  @override
  String get deeperSimpleLead =>
      'Het idee van de kaart, zoals je het aan een nieuwsgierige tienjarige zou vertellen.';

  @override
  String get deeperSidesLead =>
      'De sterkste argumenten van beide kanten, en wat de vraag zou beslechten.';

  @override
  String get deeperExampleLead =>
      'Een moment uit een gewone dag waarop dit idee opduikt.';

  @override
  String get deeperQuizLead =>
      'Een geval dat de kaart niet noemt: één vraag, drie antwoorden.';

  @override
  String get deeperYourTakeLead =>
      'Wat er klopt aan je redenering, waar die wankelt, en een vraag om haar te toetsen.';

  @override
  String get deeperAskLead =>
      'Alles waar de kaart je over aan het denken zette.';

  @override
  String get deeperSideA => 'De ene kant';

  @override
  String get deeperSideB => 'De andere kant';

  @override
  String get deeperVersus => 'VS';

  @override
  String get deeperRetry => 'Opnieuw proberen';

  @override
  String get deeperSimpleGo => 'Leg het me uit';

  @override
  String get deeperSidesGo => 'Laat beide kanten zien';

  @override
  String get deeperExampleGo => 'Geef me een voorbeeld';

  @override
  String get deeperQuizGo => 'Test me';

  @override
  String get bookOfTheWeek => 'Boek van de week';

  @override
  String bookIdeas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ideeën',
      one: '1 idee',
    );
    return '$_temp0';
  }

  @override
  String bookMoreTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n ideeën uit dit boek',
      one: 'Nog één idee uit dit boek',
    );
    return '$_temp0';
  }

  @override
  String get bookMoreLine =>
      'Het hele boek met Astute+, en elke week nieuwe gratis boeken.';

  @override
  String get bookMoreGo => 'Lees het hele boek';

  @override
  String bookMinutes(int n) {
    return '$n min';
  }

  @override
  String get bookStart => 'Begin met lezen';

  @override
  String get bookContinue => 'Verder lezen';

  @override
  String get bookAgain => 'Opnieuw lezen';

  @override
  String get bookTheIdeas => 'De ideeën';

  @override
  String get bookRecommendedBy => 'Aanbevolen door';

  @override
  String get bookFreeThisWeek => 'Gratis deze week';

  @override
  String get booksSeeAll => 'Alles bekijken';

  @override
  String get booksLibraryTitle => 'Alle boeken';

  @override
  String get bookDoneTitle => 'Boek uit';

  @override
  String bookDoneLine(int ideas, int minutes) {
    return '$ideas grote ideeën, in $minutes minuten.';
  }

  @override
  String bookDoneCount(int count) {
    return 'Boeken uit: $count';
  }

  @override
  String get bookDoneNext => 'Volgend boek';

  @override
  String get bookDoneGo => 'Openen';

  @override
  String bookRetold(String title, String author) {
    return 'De ideeën uit $title van $author, in Astutes eigen woorden. Het hele boek vind je in de boekhandel.';
  }

  @override
  String get foundersTitle => 'Wat oprichters lezen';

  @override
  String founderBookCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n boeken',
      one: '1 boek',
    );
    return '$_temp0';
  }

  @override
  String get founderTheirBooks => 'Aanbevolen boeken';

  @override
  String founderRole(String id, String role) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'bill_gates': 'Medeoprichter van Microsoft',
      'warren_buffett': 'De belegger die Berkshire Hathaway groot maakte',
      'mark_zuckerberg': 'Oprichter van Facebook',
      'charlie_munger': 'Partner van Warren Buffett bij Berkshire Hathaway',
      'marc_andreessen': 'Medeoprichter van Netscape en Andreessen Horowitz',
      'tobi_lutke': 'Oprichter van Shopify',
      'naval_ravikant': 'Medeoprichter van AngelList',
      'other': '$role',
    });
    return '$_temp0';
  }

  @override
  String founderWhere(String id, String where) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'gates_summer': 'GatesNotes, zijn boeken voor de zomer',
      'berkshire_meeting': 'de jaarvergadering van Berkshire Hathaway',
      'berkshire_letter':
          'zijn brief aan de aandeelhouders van Berkshire Hathaway',
      'year_of_books': 'A Year of Books, op Facebook',
      'publisher_praise': 'zijn lof voor het boek, bij de uitgever',
      'ferriss_five': 'The Tim Ferriss Show, bij de vijf beste boeken die hij heeft gelezen',
      'other': '$where',
    });
    return '$_temp0';
  }

  @override
  String founderAbout(String name) {
    return 'Dit zijn boeken die $name in het openbaar aanraadde, met de geciteerde woorden en waar ze werden gezegd. $name heeft geen enkele band met Astute.';
  }

  @override
  String founderPhoto(String author, String licence) {
    return 'Foto: $author, $licence, Wikimedia Commons, bijgesneden';
  }

  @override
  String founderAlso(String names) {
    return 'Ook aanbevolen door $names';
  }

  @override
  String get firstCardTitle => 'Je eerste kaart';

  @override
  String get firstCardSwipeOn => 'Veeg om verder te gaan';

  @override
  String get trialOfferTitle => 'Probeer heel Astute+.';

  @override
  String get trialOfferMark => 'Astute+.';

  @override
  String get trialOfferLine =>
      'De vijf kaarten van vandaag wachten hoe dan ook op je.';

  @override
  String get trialStepToday => 'Vandaag';

  @override
  String get trialStepTodayLine => 'Heel Astute+ gaat open. Je betaalt niets.';

  @override
  String trialStepDay(int day) {
    return 'Dag $day';
  }

  @override
  String trialStepReminderLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'We sturen je een melding: nog $days dagen.',
      one: 'We sturen je een melding: nog 1 dag.',
    );
    return '$_temp0';
  }

  @override
  String get trialStepChargeLine =>
      'Wordt elk jaar verlengd. Zeg minstens 24 uur van tevoren op en je betaalt niets.';

  @override
  String get trialOfferStart => 'Start de proefperiode';

  @override
  String get trialOfferFree => 'Gratis doorgaan';

  @override
  String get paywallStepFree => 'Alles gratis';

  @override
  String get paywallStepRemind => 'We herinneren je eraan';

  @override
  String get paywallChargedToday => 'Vandaag afgeschreven · Altijd opzegbaar';

  @override
  String paywallGoalTitle(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'Voor wie betere beslissingen wil nemen.',
      'money': 'Voor wie zich met geld niet laat beetnemen.',
      'people': 'Voor wie mensen wil begrijpen.',
      'news': 'Voor wie niet intrapt op koppen.',
      'health': 'Voor wie bewijs wil over gezondheid.',
      'business': 'Voor wie op het werk helder wil zien.',
      'other': 'Voor wie helder wil zien.',
    });
    return '$_temp0';
  }

  @override
  String paywallGoalMark(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'beslissingen',
      'money': 'geld',
      'people': 'mensen',
      'news': 'koppen.',
      'health': 'gezondheid.',
      'business': 'helder',
      'other': 'helder',
    });
    return '$_temp0';
  }

  @override
  String paywallMadeLine(String subjects) {
    return 'Vijf kaarten per dag uit $subjects, op jouw niveau. Wat je mist, komt terug tot het blijft hangen. En je ziet jezelf veranderen, week na week.';
  }

  @override
  String subjectsTwo(String a, String b) {
    return '$a en $b';
  }

  @override
  String subjectsThree(String a, String b, String c) {
    return '$a, $b en $c';
  }

  @override
  String get firstWeekTitle => 'Je eerste week';

  @override
  String get firstMonthTitle => 'Je eerste maand';

  @override
  String firstOfferDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dagen gelezen',
      one: 'Eén dag gelezen',
    );
    return '$_temp0';
  }

  @override
  String get firstWeekBest => 'De beste kaart van de week';

  @override
  String get firstMonthBest => 'De beste kaart van de maand';

  @override
  String firstOfferBestWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'said': 'Je hebt er iemand over verteld.',
      'liked': 'Je vond hem goed.',
      'saved': 'Je hebt hem bewaard.',
      'changed': 'Hij veranderde je mening.',
      'right': 'Je had hem goed.',
      'other': 'Je hebt hem gehouden.',
    });
    return '$_temp0';
  }

  @override
  String firstOfferTrialTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+, $days dagen gratis',
      one: 'Astute+, een dag gratis',
    );
    return '$_temp0';
  }

  @override
  String get firstOfferPlusLine =>
      'Elke dag alle vijf kaarten voor jou gekozen, elke cursus en boeken in 15 minuten.';

  @override
  String get firstOfferNotNow => 'Niet nu';

  @override
  String get listenEntry => 'Luister naar de vijf van vandaag';

  @override
  String get listenEntryShort => 'Luisteren';

  @override
  String get listenTitle => 'De vijf van vandaag';

  @override
  String get listenQuestion => 'Vraag';

  @override
  String get listenThink => 'Denk even na…';

  @override
  String get listenAnswer => 'Antwoord';

  @override
  String get listenPreparing => 'De stem wordt klaargezet…';

  @override
  String get listenWaiting => 'De volgende kaart komt eraan…';

  @override
  String get listenFreeNote =>
      'De eerste kaart is gratis; de rest hoort bij Astute+.';

  @override
  String get listenOfferTitle => 'De andere kaarten van vandaag, voorgelezen';

  @override
  String get listenOfferLine =>
      'Met Astute+ hoor je elke dag alle vijf, ook met je scherm vergrendeld.';

  @override
  String get listenNothing => 'Op deze kaart valt niets te horen';

  @override
  String get listenCardUnavailable => 'Nu niet beschikbaar';

  @override
  String get listenUnavailable =>
      'Luisteren is nu niet beschikbaar. Probeer het later opnieuw.';

  @override
  String get listenTomorrow =>
      'Dat was het luisteren voor vandaag: morgen meer.';

  @override
  String get listenDone => 'Alle kaarten van vandaag, beluisterd.';

  @override
  String get listenAgain => 'Opnieuw luisteren';

  @override
  String get listenNextCard => 'Volgende kaart';

  @override
  String summaryReadIn(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Lees in $minutes minuten',
      one: 'Lees in 1 minuut',
    );
    return '$_temp0';
  }

  @override
  String get summaryContinue => 'Verder lezen';

  @override
  String get summaryAgain => 'Opnieuw lezen';

  @override
  String summaryPartOf(int part, int of) {
    return 'Deel $part van $of';
  }

  @override
  String summaryMinutesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'nog $n min',
      one: 'nog 1 min',
    );
    return '$_temp0';
  }

  @override
  String summaryListenFor(int minutes) {
    return 'Luisteren · $minutes min';
  }

  @override
  String get summaryPause => 'Pauze';

  @override
  String get summaryResume => 'Verder luisteren';

  @override
  String get summaryFreeNote =>
      'Het eerste deel is gratis; de rest hoort bij Astute+.';

  @override
  String get summaryTitle => 'De samenvatting';

  @override
  String get summaryNowPlaying => 'Speelt nu';

  @override
  String get summaryNextPart => 'Volgend deel';

  @override
  String get summaryFinish => 'Afronden';

  @override
  String get summaryContents => 'Inhoud';

  @override
  String summaryDoneTitle(String title) {
    return 'Je hebt $title gelezen';
  }

  @override
  String get summaryDoneLine =>
      'De kaarten van het boek zorgen dat de ideeën blijven hangen.';

  @override
  String get summaryToCards => 'De ideeën als kaarten';

  @override
  String get summaryBackToBook => 'Terug naar het boek';

  @override
  String get summaryGateTitle =>
      'De rest van deze samenvatting hoort bij Astute+';

  @override
  String summaryGateLine(int parts) {
    return 'Alle $parts delen, om te lezen en te beluisteren, van elk boek. De boeken van de week zijn gratis voor iedereen.';
  }

  @override
  String get summaryNeedsNetwork =>
      'Deze samenvatting heeft één keer internet nodig.';

  @override
  String get bookAudioBack => '15 seconden terug';

  @override
  String get bookAudioWaiting => 'Het volgende deel komt eraan…';

  @override
  String get bookAudioDone => 'Tot het eind beluisterd.';

  @override
  String get bookAudioOfferTitle => 'Luister naar de rest van het boek';

  @override
  String get bookAudioOfferLine =>
      'Met Astute+ wordt elke samenvatting helemaal voorgelezen, ook met je scherm vergrendeld.';

  @override
  String get bookAudioStop => 'Stoppen met luisteren';

  @override
  String get bookAudioOpen => 'Speler openen';

  @override
  String get inviteSection => 'Vrienden';

  @override
  String get inviteRow => 'Nodig een vriend uit';

  @override
  String get inviteRowLine => 'Een week Astute+ voor jullie allebei';

  @override
  String get inviteCodeRow => 'Heb je een code?';

  @override
  String get inviteCodeAccepted => 'Code geaccepteerd';

  @override
  String get inviteCodeAcceptedLine =>
      'Je week begint als je je eerste dag afmaakt';

  @override
  String get inviteSheetLine =>
      'Stuur een vriend je code. Als die zijn eerste dag afmaakt, de vijf kaarten, krijgen jullie allebei een week Astute+.';

  @override
  String get inviteYourCode => 'Je code';

  @override
  String get inviteCopy => 'Kopiëren';

  @override
  String get inviteSend => 'Uitnodiging versturen';

  @override
  String inviteRules(int cap) {
    return 'Geldt voor een nieuw account dat nooit Astute+ had. Je krijgt tot $cap weken per jaar.';
  }

  @override
  String inviteWeeksSoFar(int n, int cap) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n van $cap weken dit jaar',
      one: '1 van $cap weken dit jaar',
    );
    return '$_temp0';
  }

  @override
  String inviteCapped(int cap) {
    return 'Je hebt de $cap weken van dit jaar gehad. Je vrienden krijgen hun week nog steeds.';
  }

  @override
  String inviteMessage(String code, String link) {
    return 'Doe mee met Astute: vijf kaarten per dag om scherp te blijven. Met mijn code $code krijgen we allebei een week Astute+ zodra je je eerste dag afmaakt.\n$link';
  }

  @override
  String inviteMessageCapped(String code, String link) {
    return 'Doe mee met Astute: vijf kaarten per dag om scherp te blijven. Met mijn code $code krijg je een week Astute+ cadeau zodra je je eerste dag afmaakt.\n$link';
  }

  @override
  String get inviteCodeTitle => 'De code van een vriend';

  @override
  String get inviteCodeLine =>
      'Typ de code die een vriend je stuurde. Als je je eerste dag afmaakt, krijgen jullie allebei een week Astute+.';

  @override
  String get inviteCodeUse => 'Code gebruiken';

  @override
  String get inviteCodeWaitingLine =>
      'Maak je eerste dag af, de vijf kaarten: dan begint de week Astute+, voor jou en voor de vriend die je uitnodigde.';

  @override
  String get inviteRefusedUnknown =>
      'Die code bestaat niet. Controleer de tekens en probeer het opnieuw.';

  @override
  String get inviteRefusedOwn =>
      'Dat is je eigen code: stuur hem naar een vriend.';

  @override
  String get inviteRefusedUsed => 'Je hebt al de code van een vriend gebruikt.';

  @override
  String get inviteRefusedLate =>
      'Codes zijn voor nieuwe accounts, in hun eerste week.';

  @override
  String get inviteRefusedPlus =>
      'Codes zijn voor accounts die nooit Astute+ hadden.';

  @override
  String get inviteSuccessTitle => 'Een week Astute+, cadeau.';

  @override
  String get inviteSuccessPlan => 'Astute+ · één week';

  @override
  String inviteSuccessUntil(String date) {
    return 'Tot $date';
  }

  @override
  String get inviteSuccessFoot =>
      'Niets te betalen en niets op te zeggen: daarna heb je weer het gratis abonnement.';

  @override
  String inviteEarned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n vrienden maakten hun eerste dag af: $n weken Astute+ voor jou.',
      one: 'Een vriend maakte zijn eerste dag af: een week Astute+ voor jou.',
    );
    return '$_temp0';
  }

  @override
  String get firstDayTitle => 'Je eerste dag zit erop';

  @override
  String firstDayRight(int right, int total) {
    return 'Je had er $right van de $total goed.';
  }

  @override
  String get firstDayRemind => 'Herinner me morgen';

  @override
  String firstDayReminded(String time) {
    return 'We herinneren je morgen om $time.';
  }

  @override
  String firstDaySureEven(int sure, int right, int total) {
    return 'Je was $sure% zeker en had er $right van de $total goed: bijna gelijk op.';
  }

  @override
  String firstDaySureUnder(int sure, int right, int total) {
    return 'Je was $sure% zeker en had er $right van de $total goed: je weet meer dan je denkt.';
  }

  @override
  String firstDaySureOver(int sure, int right, int total) {
    return 'Je was $sure% zeker en had er $right van de $total goed. Over een paar dagen zie je wat jouw ‘zeker’ waard is.';
  }

  @override
  String get firstDayOpensTomorrow => 'morgen';

  @override
  String get firstDaySeeYou => 'Tot morgen';

  @override
  String get earlyReadingTag => 'Eerste indruk';

  @override
  String earlyReadingAll(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n keer $level%, en je had elke keer gelijk',
      two: 'twee keer $level%, en je had beide keren gelijk',
      one: 'één keer $level%, en je had gelijk',
    );
    return 'Tot nu toe: je zei $_temp0.';
  }

  @override
  String earlyReadingNone(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n keer $level%, en je zat er elke keer naast',
      two: 'twee keer $level%, en je zat er beide keren naast',
      one: 'één keer $level%, en je zat ernaast',
    );
    return 'Tot nu toe: je zei $_temp0.';
  }

  @override
  String earlyReadingSome(int level, int n, int right) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n keer',
      two: 'twee keer',
    );
    String _temp1 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right keer',
      two: 'twee keer',
      one: 'één keer',
    );
    return 'Tot nu toe: je zei $_temp0 $level%, en je had $_temp1 gelijk.';
  }

  @override
  String get journeyClearEyebrow => 'Deze week zichtbaar';

  @override
  String journeyClearBlind(String subject) {
    return 'Je blinde vlek: $subject';
  }

  @override
  String journeyClearStrong(String subject) {
    return 'Je sterke punt: $subject';
  }

  @override
  String journeyClearShare(String pct, int n) {
    return '$pct goed, bij je laatste $n antwoorden in dit vak.';
  }

  @override
  String journeyClearMemoryDays(int days, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dagen',
      two: 'twee dagen',
      one: 'een dag',
    );
    return 'Na $_temp0 weet je er nog $right van de $of.';
  }

  @override
  String journeyClearMemoryWeeks(int weeks, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weken',
      one: 'een week',
    );
    return 'Na $_temp0 weet je er nog $right van de $of.';
  }

  @override
  String get journeyClearBlindNotYet =>
      'Zes antwoorden in twee vakken, en hier staat het vak dat je het vaakst mist.';

  @override
  String get journeyClearStrongNotYet =>
      'Zes antwoorden in één vak, en hier staat het vak waar je het sterkst in bent.';

  @override
  String journeyClearSureNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Nog $n antwoorden met hoe zeker, en hier verschijnt een eerste indruk.',
      one: 'Nog één antwoord met hoe zeker, en hier verschijnt een eerste indruk.',
    );
    return '$_temp0';
  }

  @override
  String get journeyClearMemoryNotYet =>
      'Kaarten komen terug na 2, 7 en 21 dagen: hier zie je hoeveel je er nog weet.';

  @override
  String get journeyPreviewDoor =>
      'Elke week een ander getal. Astute+ opent de rest.';

  @override
  String weekSheetOf(String date) {
    return 'De week van $date';
  }

  @override
  String weekSheetRightValue(int right, int n) {
    return '$right van $n';
  }

  @override
  String get weekSheetRightLabel => 'Goede antwoorden';

  @override
  String weekSheetAcross(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'bij $n antwoorden',
      one: 'bij 1 antwoord',
    );
    return '$_temp0';
  }

  @override
  String get weekSheetOverLabel => 'Waar je jezelf te veel vertrouwt';

  @override
  String get weekSheetMemoryLabel => 'Wat je nog weet';

  @override
  String get weekSheetAccount => 'Bewaar je week op elke telefoon';

  @override
  String giftTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ is $days dagen van jou.',
      one: 'Astute+ is een dag van jou.',
    );
    return '$_temp0';
  }

  @override
  String get giftMark => 'van jou';

  @override
  String get giftLine => 'Geen creditcard, niets op te zeggen.';

  @override
  String get giftStepEndLine =>
      'Weer het gratis abonnement. Er wordt niets afgeschreven.';

  @override
  String get giftStart => 'Begin met lezen';

  @override
  String giftEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ is nog $days dagen van jou.',
      one: 'Laatste dag van Astute+.',
    );
    return '$_temp0';
  }

  @override
  String giftPlanUntil(String date) {
    return 'Astute+ · cadeau tot $date';
  }

  @override
  String get giftEndEyebrow => 'Je cadeau is voorbij';

  @override
  String giftEndTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Je $days dagen met Astute+.',
      one: 'Je dag met Astute+.',
    );
    return '$_temp0';
  }

  @override
  String get giftEndDaysLabel => 'dagen gelezen';

  @override
  String giftEndBackRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'eerst fout, toen goed',
      one: 'eerst fout, toen goed',
    );
    return '$_temp0';
  }

  @override
  String get giftLossTitle => 'Vanaf vandaag, met het gratis abonnement';

  @override
  String giftLossRandom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n van je vijf kaarten komen willekeurig.',
      one: 'Eén van je vijf kaarten komt willekeurig.',
    );
    return '$_temp0';
  }

  @override
  String get giftLossMisses =>
      'Wat je mist, komt niet meer terug in je vijf: het wacht in Ontdek.';

  @override
  String get giftLossAsk => 'De assistent bij elke kaart blijft bij Astute+.';

  @override
  String get giftKeep => 'Astute+ houden';

  @override
  String sixthRandomToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Vandaag kwamen er $n van je vijf willekeurig.',
      one: 'Vandaag kwam er één van je vijf willekeurig.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTodayPlus =>
      'Met Astute+ waren alle vijf voor jou gekozen.';

  @override
  String sixthRandomTomorrow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Morgen komen er $n van je vijf willekeurig.',
      one: 'Morgen komt er één van je vijf willekeurig.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTomorrowPlus =>
      'Met Astute+ alle vijf voor jou gekozen: uit je mix, op jouw niveau.';

  @override
  String sixthSureWrong(String sure) {
    return 'Vandaag had je er één fout waar je $sure zeker van was.';
  }

  @override
  String get sixthSureWrongPlus => 'Met Astute+ komt hij terug in je vijf.';

  @override
  String sixthMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten die je fout had, zijn terug: ze wachten in Ontdek.',
      one: 'Een kaart die je fout had, is terug: hij wacht in Ontdek.',
    );
    return '$_temp0';
  }

  @override
  String get sixthMissesPlus =>
      'Met Astute+ komt wat je mist terug in je vijf, één per dag.';

  @override
  String sixthLevel(String subject, int right, int of) {
    return 'In $subject heb je er $right van de $of goed.';
  }

  @override
  String sixthLevelPlus(String subject) {
    return 'Met Astute+ gingen je kaarten over $subject een niveau omhoog.';
  }

  @override
  String get paywallScience =>
      'Kalibratie is te meten en met feedback te trainen. Astute meet de jouwe.';

  @override
  String get paywallScienceSource => 'Voorspellingsonderzoek: Tetlock, Mellers';

  @override
  String get paywallWarnBefore =>
      'We waarschuwen je twee dagen voor de afschrijving';

  @override
  String get plusInTheAppAndroid =>
      'Astute+ zit in de app: download Astute op Android om je gratis proefperiode te starten. Binnenkort ook op iPhone.';

  @override
  String get exploreCapTitle => 'Voor vandaag stopt Ontdek hier.';

  @override
  String exploreCapLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Je hebt naast je vijf $n kaarten gelezen. Morgen meer.',
      one: 'Je hebt naast je vijf één kaart gelezen. Morgen meer.',
    );
    return '$_temp0';
  }

  @override
  String get exploreCapPlus => 'Met Astute+ heeft Ontdek geen einde.';

  @override
  String todayLineSure(int right, int asked, int sure) {
    return 'Gisteren $right van de $asked, en je was $sure% zeker.';
  }

  @override
  String todayLineRight(int right, int asked) {
    return 'Gisteren $right van de $asked.';
  }

  @override
  String get todayLineRead => 'Gisteren las je ze alle vijf.';

  @override
  String todayLineFirstSubject(String subject) {
    return 'Vandaag je eerste kaart over $subject.';
  }

  @override
  String freezeSavedLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Je sloeg $days dagen over: je reeks is veilig.',
      one: 'Gisteren sloeg je over: je reeks is veilig.',
    );
    return '$_temp0';
  }

  @override
  String freezeCoversLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Sla je een dag over, dan houdt je reeks stand: je hebt $n freezes.',
      one: 'Sla je een dag over, dan houdt je reeks stand: je hebt 1 freeze.',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentEyebrow => 'Op rij';

  @override
  String streakMomentUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dagen',
      one: 'dag',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentWeek =>
      'Een hele week. Morgen is er één kaart meer van de vijf voor jou gekozen.';

  @override
  String streakMomentNext(int next) {
    return 'Morgen worden het er $next.';
  }

  @override
  String get deeperWatchMore => 'Bekijk de video';

  @override
  String get introTopicsTitle => 'Twintig vakken';

  @override
  String get introMixTitle => 'Jij kiest de mix';

  @override
  String get introMixLine =>
      'Zet een vak lager om er minder van te zien, of helemaal uit.';

  @override
  String get introThirtyTitle => 'Twee minuten per dag';

  @override
  String get introThirtyLine =>
      'Eén melding, vijf kaarten, en een reeks die je niet wilt breken.';

  @override
  String introNotifyWhen(String time) {
    return 'Morgen, $time';
  }

  @override
  String get introNotifyLine => 'Je vijf staan klaar.';

  @override
  String get introOneOfFive => '1 VAN 5';

  @override
  String get introDayOne => 'DAG 2';

  @override
  String get introTapTomorrow => 'TIK MORGEN OM HET TE ONTDEKKEN';

  @override
  String get introDayOneTomorrow => 'DAG 1 · VANDAAG';

  @override
  String get introDaySevenStreak => 'DAG 7 · EERSTE REEKS';

  @override
  String get introRainLine =>
      'Elke ochtend vijf nieuwe, getrokken uit alle twintig.';

  @override
  String get gameStepSixty1 => 'Acht beweringen, één minuut';

  @override
  String get gameStepSixty2 => 'Tik snel Waar of Onwaar';

  @override
  String get gameStepSixty3 => 'Houd je reeks vast';

  @override
  String get gameStepBigger1 => 'Twee kaarten, twee getallen';

  @override
  String get gameStepBigger2 => 'Tik op de grootste';

  @override
  String get gameStepBigger3 => 'Leer de echte cijfers';

  @override
  String get gameStepRange1 => 'Raad het getal';

  @override
  String get gameStepRange2 => 'Kies hoe breed je marge is';

  @override
  String get gameStepRange3 => 'Smal en goed levert het meest op';

  @override
  String get gameStepOrder1 => 'Vier momenten uit de geschiedenis';

  @override
  String get gameStepOrder2 => 'Zet ze op volgorde';

  @override
  String get gameStepOrder3 => 'Zie de jaartallen';

  @override
  String get gameVerdictTop => 'Foutloos!';

  @override
  String get gameVerdictGood => 'Super!';

  @override
  String get gameVerdictOk => 'Goed gedaan';

  @override
  String get gameVerdictLow => 'Ga zo door';

  @override
  String get gameNoBest => 'Je eerste ronde';

  @override
  String get personalWhyTitle => 'Waarom wil je leren?';

  @override
  String get personalWhyLine => 'Kies wat het best bij je past.';

  @override
  String get personalWhyWork => 'Voor mijn werk';

  @override
  String get personalWhyWorkLine => 'Scherper in wat ik doe';

  @override
  String get personalWhyCuriosity => 'Uit nieuwsgierigheid';

  @override
  String get personalWhyCuriosityLine => 'Ik wil weten hoe dingen werken';

  @override
  String get personalWhyImpress => 'Om indruk te maken';

  @override
  String get personalWhyImpressLine => 'Iets goeds te vertellen aan tafel';

  @override
  String get personalTimeTitle => 'Hoeveel tijd per dag?';

  @override
  String get personalTimeLine => 'Weinig en vaak wint van veel en zelden.';

  @override
  String personalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get personalTime2Line => 'Zo lang als een koffie';

  @override
  String get personalTime5Line => 'Vijf kaarten, rustig aan';

  @override
  String get personalTime10Line => 'Vijf kaarten en het waarom erachter';

  @override
  String get personalWhenTitle => 'Wanneer lees je meestal?';

  @override
  String get personalWhenLine =>
      'Dan herinneren we je eraan. Je kunt het altijd wijzigen.';

  @override
  String get personalWhenMorning => '\'s Ochtends';

  @override
  String get personalWhenLunch => 'In een pauze';

  @override
  String get personalWhenEvening => '\'s Avonds';

  @override
  String get personalGoalTitle => 'Stel een doel';

  @override
  String personalGoalLine(int minutes) {
    return '$minutes minuten per dag. Hoeveel dagen op rij?';
  }

  @override
  String get personalGoalUnit => 'dagen op rij';

  @override
  String get personalGoalPopular => 'Aanbevolen';

  @override
  String personalGoalCommit(int days) {
    return 'Ik doe $days dagen';
  }

  @override
  String get personalGoalMeaning3 => 'Een eerste proefje';

  @override
  String get personalGoalMeaning3Line =>
      'Genoeg om te zien of het iets voor je is.';

  @override
  String get personalGoalMeaning7 => 'Een hele week';

  @override
  String get personalGoalMeaning7Line => 'Zeven dagen, vijfendertig kaarten.';

  @override
  String get personalGoalMeaning14 => 'Twee hele weken';

  @override
  String get personalGoalMeaning14Line => 'Veertien dagen, zeventig kaarten.';

  @override
  String get personalGoalMeaning30 => 'Een hele maand';

  @override
  String get personalGoalMeaning30Line =>
      'Dertig dagen, honderdvijftig kaarten.';

  @override
  String personalGoalCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieuwe dingen die je weet',
      one: '1 nieuw ding dat je weet',
    );
    return '$_temp0';
  }

  @override
  String get paywallWhyWorkTitle => 'Op je werk\nlaat je je niets wijsmaken.';

  @override
  String get paywallWhyWorkMark => 'wijsmaken.';

  @override
  String get paywallWhyCuriousTitle => 'Nieuwsgierig,\nmaar niet naïef.';

  @override
  String get paywallWhyCuriousMark => 'Nieuwsgierig,';

  @override
  String get paywallWhyImpressTitle => 'Het beste verhaal.\nEn het is waar.';

  @override
  String get paywallWhyImpressMark => 'waar.';

  @override
  String streakGoalKept(int goal) {
    return '$goal op rij: doel gehaald.';
  }

  @override
  String streakGoalToGo(int goal, int left) {
    return 'Je doel: $goal op rij. Nog $left.';
  }

  @override
  String get moreLikeThis => 'Meer zoals dit';

  @override
  String moreOfSubject(String subject) {
    return 'Meer $subject';
  }

  @override
  String lessOfSubject(String subject) {
    return 'Minder $subject';
  }

  @override
  String get notifPreTitle => 'Je vijf, precies op tijd';

  @override
  String get notifPreLine =>
      'Eén melding per dag met de vraag die op je wacht. De tijd wijzig je in Profiel.';

  @override
  String get notifPreYes => 'Aanzetten';

  @override
  String get notifPreNotNow => 'Niet nu';

  @override
  String placePillNear(String place) {
    return 'Bij $place';
  }

  @override
  String placePillIn(String place) {
    return 'In $place';
  }

  @override
  String get newsAllOfToday => 'Alles van vandaag';

  @override
  String get newsTodaysNews => 'Het nieuws van vandaag';

  @override
  String get newsOverview => 'Overzicht';

  @override
  String get newsExplainSimply => 'Simpel uitgelegd';

  @override
  String get newsTwoSides => 'Twee kanten';

  @override
  String get newsHowWeGotHere => 'Hoe het zover kwam';

  @override
  String get newsListen => 'Luister';

  @override
  String get newsListenAll => 'Alles beluisteren';

  @override
  String newsMinutes(int n) {
    return '$n min';
  }

  @override
  String newsDeskToday(String desk) {
    return '$desk vandaag';
  }

  @override
  String newsStories(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n berichten',
      one: '1 bericht',
    );
    return '$_temp0';
  }

  @override
  String get newsSeeAll => 'Alles';

  @override
  String get newsLead => 'Opening';

  @override
  String get newsMoreLikeThis => 'Meer berichten zoals dit?';

  @override
  String get newsSourcesChecked => 'Elke bewering ermee gecontroleerd';

  @override
  String get profileTipTitle => 'Maak het van jou';

  @override
  String get profileTipLine =>
      'In je Profiel kun je je vakken wijzigen, de vaardigheden kiezen die je wilt opbouwen en je herinnering verplaatsen.';

  @override
  String get profileTipOpen => 'Profiel openen';

  @override
  String get profileTipLater => 'Later';

  @override
  String get profileTipEyebrow => 'In je profiel';

  @override
  String get notifPreNow => 'nu';

  @override
  String get profileTipShort => 'Dit pas je altijd aan in je profiel.';

  @override
  String get profileTipSubjects => 'Vakken';

  @override
  String get profileTipSkills => 'Vaardigheden';

  @override
  String get profileTipReminder => 'Herinnering';

  @override
  String get profileGuideTitle => 'Hier stem je Astute af';

  @override
  String get profileGuideLine =>
      'Vakken en vaardigheden hieronder. De herinnering achter het tandwiel.';

  @override
  String get profileGuideClose => 'Sluiten';

  @override
  String get learnTitle => 'Leren';

  @override
  String get learnLine =>
      'Van tien minuten tot een uur: kies naar de tijd die je hebt.';

  @override
  String get learnMiniTitle => 'Cursussen';

  @override
  String get learnMiniLine =>
      'Eén thema in tien kaarten, van makkelijk naar moeilijk.';

  @override
  String get learnMiniDuration => '10 kaarten · ~10 min';

  @override
  String learnLevel(int n) {
    return 'Niveau $n';
  }

  @override
  String get learnCoursesTitle => 'Cursussen';

  @override
  String get learnCoursesLine =>
      'Lange lessen om te lezen, te luisteren en te kijken.';

  @override
  String learnCourseDuration(int n, int minutes) {
    return '$n lessen · $minutes min';
  }

  @override
  String get learnBooksTitle => 'Boeken';

  @override
  String get learnBooksLine => 'Een heel boek in zo\'n 15 minuten.';

  @override
  String get learnBookDuration => '~15 min · lezen of luisteren';

  @override
  String get learnContinueCourse => 'Verder met de cursus';

  @override
  String get learnSeeAll => 'Alles bekijken';

  @override
  String get learnMiniKicker => 'Cursus';

  @override
  String get learnCourseKicker => 'Een cursus over dit thema';

  @override
  String coverMiniLabel(int n) {
    return 'Cursus · $n kaarten';
  }

  @override
  String get coverCourseLabel => 'Cursus';

  @override
  String signingInWithMethod(String method) {
    return 'Inloggen met $method…';
  }

  @override
  String get signInVeilDone => 'Je bent binnen';

  @override
  String get signInVeilLine => 'Je dagen blijven bewaard';

  @override
  String get tfWhy => 'Waarom';

  @override
  String get tfRightShort => 'Goed.';

  @override
  String tfWrongShort(String side) {
    return 'Het is $side.';
  }

  @override
  String get fiveIntroHead => 'Vijf vragen. Vijf vakken. Eén score.';

  @override
  String get fiveIntroLine =>
      'Vandaag voor iedereen dezelfde vijf. Antwoord, leg vast en zie waar je staat.';

  @override
  String get fiveIntroMinutes => 'Ongeveer 2 min';

  @override
  String fiveIntroPoints(int max) {
    return '$max punten';
  }

  @override
  String fiveIntroPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tot nu toe $n spelers',
      one: 'Tot nu toe 1 speler',
    );
    return '$_temp0';
  }

  @override
  String fiveIntroStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dagen op rij',
      one: '1 dag op rij',
    );
    return '$_temp0';
  }

  @override
  String get fiveStart => 'Spelen';

  @override
  String fiveResume(int n, int total) {
    return 'Verder · $n van $total';
  }

  @override
  String fiveVerdict(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      '0': 'Vijf pittige vandaag.',
      '1': 'Eén goed. Morgen weer vijf.',
      '2': 'Twee goed. Niet slecht.',
      '3': 'Drie goed. Degelijk.',
      '4': 'Vier goed. Scherp.',
      '5': 'Alle vijf. Foutloos.',
      'other': '$right goed.',
    });
    return '$_temp0';
  }

  @override
  String get fiveReview => 'Terugkijken';

  @override
  String get fiveScore => 'Score';

  @override
  String paywallFreeFirst(int n) {
    return 'Eerste $n';
  }

  @override
  String get xwTitle => 'De kruiswoordpuzzel van de dag';

  @override
  String get xwTile => 'Kruiswoord';

  @override
  String get xwSkill => 'Onthouden';

  @override
  String get xwAsks => 'Het nieuws van vandaag, in een klein rooster.';

  @override
  String get xwRules =>
      'Een kleine kruiswoordpuzzel, elke ochtend gemaakt uit het nieuws van de dag: elk antwoord is een woord uit een van de verhalen, elke omschrijving een zin uit het verhaal zelf. Hij meet hoeveel van wat je leest blijft hangen.';

  @override
  String get xwHow =>
      'Antwoorden hebben vier tot acht letters, zonder spaties of accenten.';

  @override
  String get xwMadeFrom => 'Gemaakt uit';

  @override
  String get xwEvergreen =>
      'Er is vandaag weinig nieuws, dus het rooster bestaat uit dingen die waar blijven.';

  @override
  String xwWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count woorden',
      one: '1 woord',
    );
    return '$_temp0';
  }

  @override
  String xwStoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verhalen',
      one: '1 verhaal',
    );
    return '$_temp0';
  }

  @override
  String get xwAcross => 'Horizontaal';

  @override
  String get xwDown => 'Verticaal';

  @override
  String xwClueHead(int number, String direction) {
    return '$number $direction';
  }

  @override
  String get xwClues => 'Omschrijvingen';

  @override
  String get xwReveal => 'Onthullen';

  @override
  String get xwRevealHint => 'Een letter, een woord of het rooster onthullen';

  @override
  String get xwDelete => 'Wissen';

  @override
  String get xwPrev => 'Vorige omschrijving';

  @override
  String get xwNext => 'Volgende omschrijving';

  @override
  String get xwCheck => 'Controleren';

  @override
  String get xwCheckHint => 'Een letter, een woord of het rooster controleren';

  @override
  String get xwCheckLine =>
      'Foute letters worden gemarkeerd. De antwoorden blijven verborgen.';

  @override
  String get xwRevealLine => 'Elke onthulde letter telt mee.';

  @override
  String get xwThisLetter => 'Deze letter';

  @override
  String get xwThisWord => 'Dit woord';

  @override
  String get xwWholeGrid => 'Het hele rooster';

  @override
  String xwOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bijna: $count letters kloppen niet.',
      one: 'Bijna: 1 letter klopt niet.',
    );
    return '$_temp0';
  }

  @override
  String xwCheckOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count letters kloppen niet.',
      one: '1 letter klopt niet.',
    );
    return '$_temp0';
  }

  @override
  String get xwCheckFine => 'Tot nu toe alles goed.';

  @override
  String get xwCheckEmpty => 'Nog niets om te controleren.';

  @override
  String xwChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foute letters werden aangewezen.',
      one: '1 foute letter werd aangewezen.',
    );
    return '$_temp0';
  }

  @override
  String get xwMarked => 'als fout gemarkeerd';

  @override
  String xwSolved(String time) {
    return 'Opgelost in $time';
  }

  @override
  String get xwClean => 'Elk vakje zelf ingevuld.';

  @override
  String get xwFromNews => 'Elk woord stond in het nieuws van vandaag.';

  @override
  String xwHelped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Opgelost, met $count onthulde letters.',
      one: 'Opgelost, met 1 onthulde letter.',
    );
    return '$_temp0';
  }

  @override
  String get xwTime => 'Tijd';

  @override
  String get xwShown => 'Onthulde letters';

  @override
  String get xwWords => 'Woorden';

  @override
  String get xwStories => 'De verhalen erin';

  @override
  String xwSquare(int row, int column, String letter) {
    return 'Rij $row, kolom $column, $letter';
  }

  @override
  String get xwEmpty => 'leeg';

  @override
  String get newsWeek => 'Deze week';

  @override
  String get newsWeekTitle => 'De week in nieuws';

  @override
  String newsWeekInMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Je week in $n minuten',
      one: 'Je week in één minuut',
    );
    return '$_temp0';
  }

  @override
  String newsWeekCount(int stories, int themes) {
    String _temp0 = intl.Intl.pluralLogic(
      stories,
      locale: localeName,
      other: '$stories verhalen',
      one: '1 verhaal',
    );
    String _temp1 = intl.Intl.pluralLogic(
      themes,
      locale: localeName,
      other: '$themes thema\'s',
      one: '1 thema',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String newsWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tot nu toe $n dagen nieuws',
      one: 'Tot nu toe 1 dag nieuws',
    );
    return '$_temp0';
  }

  @override
  String get newsWeekListen => 'Luister naar de briefing';

  @override
  String get newsWeekIntro => 'Je week in het nieuws.';

  @override
  String get newsWeekOutro =>
      'Dat was je week. Elk verhaal staat in de app als je meer wilt weten.';

  @override
  String get newsWeekEmptyTitle => 'Je week wordt nog geschreven';

  @override
  String get newsWeekEmptyBody =>
      'Elke ochtendkrant vult hem aan. Kom over een dag of twee terug voor de hele week in een paar minuten.';

  @override
  String get newsWeekTop => 'De grootste verhalen';

  @override
  String get newsWeekOpen => 'Lees de terugblik';

  @override
  String storyCardKind(int n) {
    return 'Verhaal · $n beelden';
  }

  @override
  String get storyCardPlay => 'Tik om af te spelen';

  @override
  String get todayCoverFull => 'Volledig scherm';

  @override
  String get todayCoverStory => 'Verhaal';

  @override
  String get todayCoverStart => 'Starten';

  @override
  String get todayCoverPlay => 'Afspelen';

  @override
  String get todayCoverHint => 'Opent op volledig scherm';

  @override
  String get todayFullContinue => 'Verder';

  @override
  String get playerPlaying => 'SPEELT AF';

  @override
  String get playerPreparing => 'WORDT VOORBEREID';

  @override
  String get playerPaused => 'GEPAUZEERD';

  @override
  String get playerContinueListening => 'VERDER LUISTEREN';

  @override
  String get playerPlayingFromQueue => 'UIT JE WACHTRIJ';

  @override
  String get playerPlayingFromCourse => 'UIT DE CURSUS';

  @override
  String get playerSpeed => 'Snelheid';

  @override
  String get playerSleep => 'Slaap';

  @override
  String get sharpenCheckEyebrow => 'Pas het toe';

  @override
  String get sharpenCheckRight => 'Goed';

  @override
  String get sharpenCheckNotQuite => 'Niet helemaal';

  @override
  String get sharpenExerciseEyebrow => 'Deze week';

  @override
  String get sharpenExerciseTake => 'Ik doe het';

  @override
  String get sharpenExerciseTaken => 'Op je lijst voor deze week';

  @override
  String get sharpenExerciseDone => 'Markeer als gedaan';

  @override
  String get sharpenExerciseDoneSaid => 'Gedaan. Goed volgehouden.';

  @override
  String get sharpenTakeawayTitle => 'Wat je meeneemt';

  @override
  String get sharpenTakeawayLine =>
      'Kies een zin of schrijf je eigen. Hij blijft in je profiel.';

  @override
  String get sharpenTakeawayHint => 'In je eigen woorden';

  @override
  String get sharpenTakeawayKeep => 'Bewaren';

  @override
  String get sharpenTakeawayKept => 'Bewaard in je profiel';

  @override
  String sharpenReviewEyebrow(String title) {
    return 'Terug uit $title';
  }

  @override
  String get sharpenTakeawaysProfile => 'Wat je meenam';

  @override
  String paywallTrustLine(String date) {
    return 'Zeg op vóór $date en betaal niets';
  }

  @override
  String get paywallRemindNote =>
      'We herinneren je 2 dagen voordat je proefperiode afloopt';

  @override
  String get paywallGetTitle => 'Wat je krijgt';

  @override
  String get paywallFaqTitle => 'Vragen';

  @override
  String get paywallFaqIncludeQ => 'Wat zit er in Astute+?';

  @override
  String get paywallFaqIncludeA =>
      'Alle vijf de kaarten voor jou gekozen. Een AI-assistent die ze in het Nederlands uitlegt. Elke cursus. De boeken in 15 minuten per stuk, om te lezen of te beluisteren. Elke week een notitie over waar je misgaat. De kaarten zijn voorlopig in het Engels.';

  @override
  String get paywallFaqRefundQ => 'Kan ik mijn geld terugkrijgen?';

  @override
  String get paywallFaqRefundA =>
      'Op iPhone beslist Apple: vraag het daar. Op Android vraag je het aan Google, of schrijf ons.';

  @override
  String get paywallFaqForgetQ => 'Wat als ik vergeet op te zeggen?';

  @override
  String get paywallFaqForgetA =>
      'Als je telefoon Astute meldingen laat sturen, herinneren we je twee dagen voordat een gratis proefperiode afloopt. Word je toch belast, dan kun je Apple of Google om terugbetaling vragen.';

  @override
  String get paywallFaqCancelQ => 'Hoe zeg ik op?';

  @override
  String get paywallFaqCancelA =>
      'Wanneer je wilt, bij de abonnementen van je store: op iPhone in Instellingen, onder je naam, dan Abonnementen; op Android in de Play Store, onder Betalingen en abonnementen. Of in de app: Profiel → Instellingen → Abonnement beheren.';

  @override
  String get paywallFaqBeginnerQ => 'Is het voor beginners?';

  @override
  String get paywallFaqBeginnerA =>
      'Ja. De kaarten beginnen op jouw niveau en volgen je antwoorden, en elke kaart legt zichzelf uit. Voorkennis is niet nodig.';

  @override
  String get paywallFaqMissQ => 'Wat als ik een dag mis?';

  @override
  String get paywallFaqMissA =>
      'Er gaat niets verloren. De gelezen dagen blijven staan om opnieuw te openen en de kaarten van morgen wachten op je. Je hoeft niets in te halen.';

  @override
  String get paywallReviewsTitle => 'Wat lezers zeggen';

  @override
  String get paywallReviewSource => 'Google Play';

  @override
  String paywallReviewTranslated(String language) {
    return 'Vertaald uit: $language';
  }

  @override
  String get paywallLangItalian => 'Italiaans';

  @override
  String get paywallTlToday => 'Vandaag';

  @override
  String get paywallTlTodayLine =>
      'Volledige toegang: elke kaart, cursus en elk boek';

  @override
  String get paywallTlRemindLine => 'We herinneren je';

  @override
  String get paywallTlAlmostLine => 'Je proefperiode is bijna voorbij';

  @override
  String get paywallTlStartLine =>
      'Je abonnement begint, tenzij je minstens 24 uur eerder hebt opgezegd';

  @override
  String paywallHeroTitle(String month) {
    return 'Scherper in $month';
  }

  @override
  String paywallHeroPlan(String subjects) {
    return 'Jouw plan: $subjects · 5 kaarten per dag';
  }

  @override
  String get paywallHeroPlanPlain =>
      'Jouw plan: 5 kaarten per dag, op jouw niveau';

  @override
  String paywallFinishBy(String date) {
    return 'Rond je pad af vóór $date';
  }

  @override
  String get paywallBilledMonthly => 'elke maand gefactureerd';

  @override
  String paywallCancelBefore(String date) {
    return 'Zeg 24 uur voor $date op en betaal niets';
  }

  @override
  String paywallTryFor(String price) {
    return 'Probeer voor $price';
  }

  @override
  String get paywallContinue => 'Doorgaan';

  @override
  String get paywallTrialHowTitle => 'Zo werkt je gratis proefperiode';

  @override
  String get paywallCompareTitle => 'Gratis vs. Astute+';

  @override
  String get paywallCompareFree => 'Gratis';

  @override
  String get paywallCompareDaily => 'Vijf kaarten per dag';

  @override
  String get paywallCompareWeekly => 'De boeken van de week';

  @override
  String get libraryTitle => 'Bibliotheek';

  @override
  String libraryBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n boeken',
      one: '1 boek',
    );
    return '$_temp0';
  }

  @override
  String get libraryMyList => 'Opgeslagen';

  @override
  String get libraryStarted => 'Begonnen';

  @override
  String get libraryFinished => 'Uitgelezen';

  @override
  String get libraryEmptyMyList =>
      'Bewaar een boek op zijn pagina om het later te lezen.';

  @override
  String get libraryEmptyStarted => 'Boeken die je begint, staan hier.';

  @override
  String get libraryEmptyFinished => 'Boeken die je uitleest, staan hier.';

  @override
  String get libraryBrowseBooks => 'Bekijk de boeken';

  @override
  String libraryProfileValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n boeken op je lijst',
      one: '1 boek op je lijst',
      zero: 'Je boeken en kaarten',
    );
    return '$_temp0';
  }

  @override
  String get bookAddToList => 'Op mijn lijst zetten';

  @override
  String get bookRemoveFromList => 'Van mijn lijst halen';

  @override
  String get bookAddedToList => 'Op je lijst gezet';

  @override
  String get bookRemovedFromList => 'Van je lijst gehaald';

  @override
  String sjKicker(String subject) {
    return 'Jouw reis in $subject';
  }

  @override
  String sjIdeasIn(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ideeën geleerd in $subject',
      one: 'idee geleerd in $subject',
    );
    return '$_temp0';
  }

  @override
  String get sjRight => 'Goed';

  @override
  String get sjThisWeek => 'Deze week';

  @override
  String get sjToReview => 'Te herhalen';

  @override
  String get sjWeeks => 'Je laatste acht weken';

  @override
  String get sjWeeksLine => 'Geleerde ideeën per week';

  @override
  String sjWeeksEmpty(String subject) {
    return 'Lees een paar kaarten over $subject en hier vullen je weken zich.';
  }

  @override
  String sjLessons(int done, int total) {
    return '$done van $total lessen';
  }

  @override
  String get sjContinue => 'Verder';

  @override
  String get sjFinished => 'Uit';

  @override
  String sjReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ideeën om te herhalen',
      one: 'Eén idee om te herhalen',
    );
    return '$_temp0';
  }

  @override
  String get sjReviewLine => 'Beantwoord ze opnieuw voor ze vervagen.';

  @override
  String sjLockedTitle(String subject) {
    return 'Zie je hele reis in $subject';
  }

  @override
  String sjLockedLine(String subject) {
    return 'Elke stap van het pad, je score, je weken en wat je moet herhalen. Alles in $subject.';
  }

  @override
  String get sjUnlock => 'Ontgrendel met Astute+';

  @override
  String coursesIndexLine(int subjects, int courses) {
    return '$subjects vakken · $courses cursussen';
  }

  @override
  String coursesSubjectLine(int courses, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      courses,
      locale: localeName,
      other: '$courses cursussen',
      one: 'Eén cursus',
    );
    return '$_temp0 · $lessons lessen';
  }

  @override
  String get voiceLimitEyebrow => 'Luisteren';

  @override
  String get voiceLimitFreeTitle => 'Dat was het gratis luisteren voor vandaag';

  @override
  String get voiceLimitFreeBody =>
      'Met het gratis abonnement luister je elke dag naar een paar berichten en lessen. Met Astute+ luister je gewoon verder.';

  @override
  String get voiceLimitFreeAction => 'Verder luisteren met Astute+';

  @override
  String get voiceLimitNotNow => 'Niet nu';

  @override
  String get voiceLimitPlusTitle => 'Je hebt vandaag flink geluisterd';

  @override
  String voiceLimitPlusBody(String when) {
    return 'Luisteren kan weer $when. Lezen kan nu al.';
  }

  @override
  String voiceLimitAtTime(String time) {
    return 'om $time';
  }

  @override
  String voiceLimitTomorrowAt(String time) {
    return 'morgen om $time';
  }

  @override
  String get voiceLimitOk => 'Begrepen';

  @override
  String get voiceUnavailableTitle => 'Luisteren is nu niet beschikbaar';

  @override
  String get voiceUnavailableBody =>
      'Probeer het zo nog eens. Elk bericht en elke les kun je intussen lezen.';

  @override
  String get voiceOfflineTitle => 'Astute is nu niet bereikbaar';

  @override
  String get voiceOfflineBody =>
      'Controleer je verbinding en tik dan opnieuw op afspelen.';

  @override
  String get voiceTomorrowTitle => 'Luisteren kan morgen weer';

  @override
  String get voiceTomorrowBody =>
      'Via deze verbinding is vandaag al veel geluisterd. Elk bericht en elke les kun je intussen lezen.';

  @override
  String get coursesEmptyTitle => 'De cursussen komen eraan';

  @override
  String get coursesEmptyLine =>
      'Lange cursussen om te lezen en te beluisteren worden nu geschreven. De cursussen en de boeken staan al klaar.';

  @override
  String get lessonSources => 'Bronnen';

  @override
  String get lessonKindRead => 'Lezen';

  @override
  String get lessonKindListen => 'Luisteren';

  @override
  String get lessonKindWatch => 'Kijken';

  @override
  String coursesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cursussen',
      one: '1 cursus',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lessen',
      one: '1 les',
    );
    return '$_temp0';
  }

  @override
  String partsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n delen',
      one: '1 deel',
    );
    return '$_temp0';
  }

  @override
  String lessonsDoneOf(int done, int total) {
    return '$done van $total lessen klaar';
  }

  @override
  String doneOf(int done, int total) {
    return '$done van $total klaar';
  }

  @override
  String hoursLabel(int h) {
    return '$h u';
  }

  @override
  String hoursMinutesLabel(int h, int m) {
    return '$h u $m min';
  }

  @override
  String get courseStart => 'Begin de cursus';

  @override
  String get courseStartAgain => 'Opnieuw beginnen';

  @override
  String courseContinueLesson(int n) {
    return 'Verder · Les $n';
  }

  @override
  String get courseListenRest => 'Luister naar de rest';

  @override
  String get courseListenAll => 'Luister naar de cursus';

  @override
  String coursePart(int n) {
    return 'Deel $n';
  }

  @override
  String lessonNumberA11y(String title, int n) {
    return '$title, les $n';
  }

  @override
  String get lessonDoneA11y => 'klaar';

  @override
  String get lessonLockedA11y => 'vergrendeld';

  @override
  String get lessonLockedFirst => 'Maak eerst de les hiervoor af.';

  @override
  String lessonOfTotal(int n, int total) {
    return 'Les $n van $total';
  }

  @override
  String get lessonFinishCourse => 'Rond de cursus af';

  @override
  String get lessonDoneNext => 'Klaar, volgende';

  @override
  String get lessonListen => 'Luister naar deze les';

  @override
  String get audioForward15 => '15 seconden vooruit';

  @override
  String get renewCancelIos =>
      'Wordt vanzelf verlengd. Altijd opzegbaar in Instellingen.';

  @override
  String get renewCancelAndroid =>
      'Wordt vanzelf verlengd. Altijd opzegbaar in Google Play.';

  @override
  String learnForShelf(String skill) {
    return 'Om te leren: $skill';
  }

  @override
  String get learnForLine => 'Kaarten voor wat je wilt leren.';

  @override
  String get libraryForYou => 'Voor jou';

  @override
  String get threePicked => 'Vandaag voor jou gekozen. Ongeveer een minuut.';

  @override
  String get slotTitle => 'Keuze van vandaag';

  @override
  String get slotSame => 'Vandaag voor iedereen hetzelfde.';

  @override
  String get slotPicked => 'Vandaag voor jou gekozen.';

  @override
  String get slotOpen => 'Openen';

  @override
  String get slotWatch => 'Bekijken';

  @override
  String slotHead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vragen. Eén score.',
      one: 'Eén vraag. Eén score.',
    );
    return '$_temp0';
  }

  @override
  String get messageHide => 'Dit bericht verbergen';

  @override
  String get messageOpen => 'Openen';

  @override
  String get messageNotNow => 'Niet nu';

  @override
  String get playerBack15 => '15 seconden terug';

  @override
  String get playerForward15 => '15 seconden vooruit';

  @override
  String get archiveSearchEvery => 'Zoek in alle kaarten';

  @override
  String get crowdTitle => 'Zo antwoordden lezers';

  @override
  String get crowdTodayTitle => 'Zo antwoordden de spelers van vandaag';

  @override
  String get crowdSidesTitle => 'Wat anderen zeggen';

  @override
  String crowdRight(int pct) {
    return '$pct% had het goed';
  }

  @override
  String crowdAnswers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count antwoorden',
      one: '1 antwoord',
    );
    return '$_temp0';
  }

  @override
  String crowdPlayers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count spelers vandaag',
      one: '1 speler vandaag',
    );
    return '$_temp0';
  }

  @override
  String crowdFewSoFar(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tot nu toe hebben $count lezers geantwoord.',
      one: 'Tot nu toe heeft 1 lezer geantwoord.',
    );
    return '$_temp0';
  }

  @override
  String crowdPct(int pct) {
    return '$pct%';
  }

  @override
  String get crowdYou => 'Jij';

  @override
  String get crowdRightAnswer => 'Juiste antwoord';

  @override
  String get crowdAnswerMark => 'Antwoord';

  @override
  String crowdMedian(String value) {
    return 'Middelste gok: $value';
  }

  @override
  String crowdAverage(String value) {
    return 'Gemiddelde gok: $value';
  }

  @override
  String crowdSameSide(int pct) {
    return '$pct% koos jouw kant';
  }

  @override
  String get crowdTooLow => 'Te laag';

  @override
  String get crowdTooHigh => 'Te hoog';

  @override
  String subjLevelNode(int n) {
    return 'Niveau $n';
  }

  @override
  String subjLevelToNext(int n, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punten',
      one: '1 punt',
    );
    return 'Nog $_temp0 tot niveau $next';
  }

  @override
  String subjLevelRead(String subject) {
    return '$subject lezen';
  }

  @override
  String get subjLevelDone => 'Klaar';

  @override
  String subjLevelUpLine(String subject, int n) {
    return '$subject, niveau $n';
  }

  @override
  String subjLevelUpTitle(String tier) {
    return 'Je nieuwe rang: $tier.';
  }

  @override
  String get subjLevelUpGo => 'Doorgaan';

  @override
  String get subjTier1 => 'Nieuwsgierig';

  @override
  String get subjTier2 => 'Enthousiast';

  @override
  String get subjTier3 => 'Bedreven';

  @override
  String get subjTier4 => 'Geleerd';

  @override
  String get subjTier5 => 'Meesterlijk';

  @override
  String cardLevelChip(int n) {
    return 'NIV. $n';
  }

  @override
  String dayEndKicker(String day, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten',
      one: '1 kaart',
    );
    return '$day · $_temp0';
  }

  @override
  String dayEndAll(String w, int n) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'three': 'Je hebt ze alle drie gelezen.',
      'four': 'Je hebt ze alle vier gelezen.',
      'five': 'Je hebt ze alle vijf gelezen.',
      'six': 'Je hebt ze alle zes gelezen.',
      'other': 'Je hebt ze alle $n gelezen.',
    });
    return '$_temp0';
  }

  @override
  String dayEndSome(int read, int n) {
    return '$read van de $n kaarten gelezen.';
  }

  @override
  String dayEndRowLevel(int n) {
    return 'niv. $n';
  }

  @override
  String dayEndNextLine(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n punten in $subject',
      one: 'Nog één punt in $subject',
    );
    return '$_temp0';
  }

  @override
  String dayEndNextTier(String tier) {
    return 'en je nieuwe rang: $tier.';
  }

  @override
  String dayEndNextLevel(int n) {
    return 'en je bereikt niveau $n.';
  }

  @override
  String get dayEndGo => 'Tot morgen';

  @override
  String get improvingKickerFirst => 'Je eerste week';

  @override
  String get improvingKicker => 'De afgelopen dagen';

  @override
  String improvingTitle(String subject) {
    return 'Je antwoordt beter in $subject.';
  }

  @override
  String get improvingTitleAll => 'Je antwoordt beter.';

  @override
  String get improvingOutOf => 'van de 10';

  @override
  String improvingDelta(int n, String day) {
    return '+$n sinds $day';
  }

  @override
  String get improvingCaption => 'goede antwoorden, de afgelopen dagen';

  @override
  String get improvingToday => 'Vandaag';

  @override
  String get improvingAlso => 'Hier ook';

  @override
  String improvingRowOutOf(int n) {
    return '$n van de 10';
  }

  @override
  String get improvingGo => 'Doorgaan';

  @override
  String get weekGoalKicker => 'Deze week';

  @override
  String weekGoalTitle(String w) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'zero': 'Nog geen dag.',
      'one': 'Eén dag van de zeven.',
      'two': 'Twee dagen van de zeven.',
      'three': 'Drie dagen van de zeven.',
      'four': 'Vier dagen van de zeven.',
      'five': 'Vijf dagen van de zeven.',
      'six': 'Zes dagen van de zeven.',
      'other': 'Zeven dagen van de zeven.',
    });
    return '$_temp0';
  }

  @override
  String weekGoalNeed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n dagen en de week is vol.',
      one: 'Nog één dag en de week is vol.',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalFull => 'Weekdoel gehaald.';

  @override
  String get weekGoalMissed =>
      'Deze week wordt niet meer vol. Maandag begin je opnieuw.';

  @override
  String get weekGoalToday => 'nu';

  @override
  String weekGoalRun(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n volle weken op rij',
      one: 'Eén volle week',
      zero: 'Nog geen volle week',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalRunNext => 'Deze kan de volgende zijn.';

  @override
  String weekGoalJollies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n freezes. ',
      one: '1 freeze. ',
      zero: 'Nog geen freeze. ',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalJollyHow =>
      'Elk dekt een gemiste dag. Je verdient er één met elke volle week.';

  @override
  String get weekGoalGo => 'Doorgaan';

  @override
  String weekGoalNudgeTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Vanaf morgen $n dagen tot een volle week',
      one: 'Nog één dag tot een volle week',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalNudgeBody => 'Morgen zijn vijf kaarten genoeg.';

  @override
  String get journeyChapterWeekGoal => 'Het weekdoel';

  @override
  String get journeyChapterLevels => 'Niveaus';

  @override
  String get lessHintTitle => 'Niets voor jou?';

  @override
  String lessHintBody(String subject) {
    return 'Sleep hem omlaag. Vanaf morgen minder kaarten over $subject.';
  }

  @override
  String get lessHintOk => 'Begrepen';

  @override
  String lessToast(String subject) {
    return 'Minder kaarten over $subject';
  }

  @override
  String get lessToastWhen => 'Vanaf morgen';

  @override
  String understoodLess(String subject) {
    return 'Minder $subject.';
  }

  @override
  String understoodMonth(int after, int before) {
    return 'Vanaf morgen ongeveer $after per maand in plaats van $before. Je andere vakken krijgen de ruimte.';
  }

  @override
  String get understoodOk => 'Prima';

  @override
  String get understoodChange => 'Mix aanpassen';

  @override
  String get suggestEyebrow => 'Deze week';

  @override
  String suggestLine(int n, String genre) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Je las $n kaarten over $genre helemaal uit.',
      one: 'Je las één kaart over $genre helemaal uit.',
    );
    return '$_temp0';
  }

  @override
  String suggestMore(String genre) {
    return 'Meer $genre';
  }

  @override
  String get suggestNo => 'Nee, bedankt';

  @override
  String suggestDone(String genre) {
    return 'Vanaf morgen meer $genre';
  }

  @override
  String get skillsHubTitle => 'Vaardigheden';

  @override
  String get skillsHubLine => 'Niet wat je weet, maar wat je kunt.';

  @override
  String get skillsHubTop => 'Het sterkst';

  @override
  String skillsHubWeek(String n) {
    return '$n deze week';
  }

  @override
  String get skillsHubPick => 'Kies wat je traint';

  @override
  String get skillMoves => 'Wat het traint';

  @override
  String skillMoveRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kaarten gelezen',
      one: '1 kaart gelezen',
      zero: 'Nog te ontdekken',
    );
    return '$_temp0';
  }

  @override
  String get skillCards => 'Kaarten';

  @override
  String get skillBooks => 'Boeken om het te trainen';

  @override
  String get skillBooksStart => 'Begin hier';

  @override
  String get skillTodayDone => 'De training van vandaag is klaar.';

  @override
  String get skillTodayMore => 'Verder trainen';

  @override
  String get skillMoveNew => 'Nog niet geprobeerd';

  @override
  String get skillTrain => '5 minuten trainen';

  @override
  String get areaCanDo => 'Wat je straks kunt';

  @override
  String get areaContinue => 'Ga verder met het pad';

  @override
  String get areaStart => 'Begin het pad';

  @override
  String get areaStepDone => 'Klaar';

  @override
  String get firstPairsTitle => 'Welke zou je openen?';

  @override
  String get firstPairsBody =>
      'Tik op de kaart die je trekt. Vier snelle keuzes.';

  @override
  String get firstPairsNeither => 'Geen van beide';

  @override
  String get firstMirrorTitle => 'Dit hebben we van je begrepen';

  @override
  String firstMirrorLoves(String subjects) {
    return 'Je wordt getrokken door: $subjects.';
  }

  @override
  String get firstMirrorOpen =>
      'Je staat open voor alles, dus we beginnen breed.';

  @override
  String get firstMirrorToday =>
      'Je vijf van vandaag zijn daarop gebouwd. Elke dag dat je leest passen ze beter bij je.';

  @override
  String get firstMirrorWhen => 'Wanneer komt het je morgen uit?';

  @override
  String get firstMirrorFix => 'Dat ben ik niet. Aanpassen';

  @override
  String get skillsPickLine => 'Kies waar je beter in wilt worden.';

  @override
  String get sixthMore => 'Het stopt niet bij vijf.';

  @override
  String get sixthMoreLine => 'In Ontdek wachten nieuwe kaarten en boeken.';

  @override
  String get goalsTitle => 'Cursussen';

  @override
  String get goalsLine => 'Eén doel per route, stap voor stap.';

  @override
  String goalStep(int n) {
    return 'Stap $n';
  }

  @override
  String get goalFirst => 'Waar sta je nu?';

  @override
  String get goalFirstLine => 'Drie vragen voor je begint';

  @override
  String get goalProve => 'Bewijs het';

  @override
  String get goalProveLine => 'Nieuwe vragen, geen hulp';

  @override
  String get goalStart => 'Begin';

  @override
  String get goalGoOn => 'Ga verder';

  @override
  String get goalUnlock => 'Ontgrendel alle cursussen';

  @override
  String get goalFreeLine =>
      'De eerste cursus die je begint is helemaal gratis.';

  @override
  String goalScore(int n, int m) {
    return '$n van $m';
  }

  @override
  String get goalBefore => 'Eerst';

  @override
  String get goalNow => 'Nu';

  @override
  String get goalNotYet => 'Nog niet helemaal.';

  @override
  String get goalNotYetLine =>
      'Neem de stappen nog eens door en probeer nieuwe vragen.';

  @override
  String get goalAgain => 'Nog eens doornemen';

  @override
  String get goalNext => 'Kies de volgende cursus';

  @override
  String get goalReached => 'Doel bereikt';

  @override
  String get goalSaid => 'Je eerste antwoord';

  @override
  String get goalTry => 'Probeer het';

  @override
  String get goalLater => 'Een week later';

  @override
  String get goalLaterLine => 'Om te zien of het is blijven hangen';

  @override
  String get goalKept => 'Het is blijven hangen.';

  @override
  String get hardTitle => 'De meesten hebben dit fout';

  @override
  String get hardLine => 'En jij?';

  @override
  String get hardRight => 'had het goed';

  @override
  String get journeySaySure => 'Hoe zeker je zegt te zijn';

  @override
  String get journeyAreRight => 'Hoe vaak je gelijk hebt';

  @override
  String get newsAsk => 'Vraag iets over dit nieuws';

  @override
  String get newsAskMatters => 'Waarom doet het ertoe?';

  @override
  String get newsAskNext => 'Wat gebeurt er nu?';

  @override
  String get newsAskMe => 'Wat verandert er voor mij?';

  @override
  String get newsAskMore => 'Vraag nog iets…';

  @override
  String get newsAskNote => 'Geschreven door AI. Het kan fout zijn.';

  @override
  String lessonUpNext(int n, int total) {
    return 'Hierna · Les $n van $total';
  }

  @override
  String firstDayOfGoal(String n, String goal) {
    return '$n van $goal';
  }

  @override
  String get aiWordsTitle => 'Mag dit naar Claude?';

  @override
  String get aiWordsBody =>
      'Wat je schrijft gaat naar Claude, de AI van Anthropic, zonder je naam. Voor de weeknotitie gaan ook je cijfers van de week mee. Je kunt dit altijd wijzigen: Profiel → Instellingen.';

  @override
  String get aiWordsYes => 'Ja, stuur maar';

  @override
  String get aiWordsRow => 'Vragen aan AI';

  @override
  String get aiWordsRowLine =>
      'Wat je aan de assistent schrijft, en je cijfers voor de weeknotitie, gaan naar Claude, de AI van Anthropic. Nooit je naam.';

  @override
  String get perkListenTitle => 'Luisteren in plaats van lezen';

  @override
  String get perkListenLine =>
      'De vijf van de dag en de boeken, voorgelezen in het Engels, ook met vergrendeld scherm.';

  @override
  String paywallFiveDiff(int n) {
    return 'Gratis zijn $n van de 5 voor jou gekozen. Met Astute+ alle 5.';
  }

  @override
  String get paywallListenTitle => 'Luister naar alle vijf,\nelke dag.';

  @override
  String get paywallListenMark => 'alle vijf,';

  @override
  String get paywallListenLine =>
      'Gratis de eerste van de dag. Met Astute+ alle vijf, en de boeken.';

  @override
  String get paywallAskTitle => 'Laat je elke kaart\nuitleggen.';

  @override
  String get paywallAskMark => 'uitleggen.';

  @override
  String get paywallAskLine =>
      'Een AI antwoordt: in simpele woorden, van twee kanten, of op jouw vraag.';

  @override
  String get paywallBooksTitle => 'Elk boek,\nin 15 minuten.';

  @override
  String get paywallBooksMark => '15 minuten.';

  @override
  String get paywallBooksLine =>
      'Gratis de boeken van de week. Met Astute+ allemaal, om te lezen of te beluisteren.';

  @override
  String get restoreShort => 'Herstellen';

  @override
  String get termsShort => 'Voorwaarden';

  @override
  String get privacyShort => 'Privacy';

  @override
  String get playerOptions => 'Meer opties';

  @override
  String get playerAtEnd => 'Einde';

  @override
  String get playerAtTheEnd => 'Aan het einde';

  @override
  String get playerQueue => 'Wachtrij';

  @override
  String get playerUpNext => 'Hierna';

  @override
  String get playerNothingNext => 'Hierna komt niets';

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
  String get playerPlayNow => 'Nu afspelen';

  @override
  String get playerPlayNext => 'Hierna afspelen';

  @override
  String get playerRemove => 'Uit de wachtrij halen';

  @override
  String get playerRestart => 'Vanaf het begin afspelen';

  @override
  String get playerQueueEmpty => 'Voeg lessen toe met “Hierna afspelen”.';

  @override
  String get playerCourseEnds => 'De cursus eindigt hier.';

  @override
  String get playerStarted => 'begonnen';

  @override
  String get playerSleepTimer => 'Slaaptimer';

  @override
  String playerStopsIn(String time) {
    return 'Stopt over $time';
  }

  @override
  String get playerSleepLine => 'De stem dooft uit. Je gaat daar verder.';

  @override
  String get playerSleepOff => 'Uit';

  @override
  String get playerSleepTurnOff => 'Uitzetten';

  @override
  String get playerMinUnit => 'min';

  @override
  String get playerHourUnit => 'uur';

  @override
  String playerMinutesSaid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minuten',
      one: '1 minuut',
    );
    return '$_temp0';
  }

  @override
  String get playerHourSaid => '1 uur';

  @override
  String get playerEndLesson => 'Einde van deze les';

  @override
  String get playerEndPart => 'Einde van dit deel';

  @override
  String get playerEndPartShort => 'Einde deel';

  @override
  String playerLessonIn(int n, String course) {
    return 'Les $n · $course';
  }

  @override
  String get courseInProgress => 'BEZIG';

  @override
  String get cardHint => 'HINT';

  @override
  String get recordShareTitle => 'Deel je staat van dienst';

  @override
  String get recordSharePrivate => 'Alleen jij ziet je antwoorden';

  @override
  String get recordCardHead => 'MIJN STAAT VAN DIENST';

  @override
  String recordSaid(String pct) {
    return 'Ik was voor $pct zeker.';
  }

  @override
  String recordRight(String pct) {
    return 'Ik had het goed in $pct van de gevallen.';
  }

  @override
  String recordEven(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tot op $n punten nauwkeurig',
      one: 'Tot op 1 punt nauwkeurig',
    );
    return '$_temp0';
  }

  @override
  String recordOver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punten te zeker',
      one: '1 punt te zeker',
    );
    return '$_temp0';
  }

  @override
  String recordUnder(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punten te onzeker',
      one: '1 punt te onzeker',
    );
    return '$_temp0';
  }

  @override
  String recordCalls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n antwoorden',
      one: '1 antwoord',
    );
    return '$_temp0';
  }

  @override
  String recordMissing(String what) {
    return 'Mis ik nog: $what';
  }

  @override
  String recordShareWords(String calls, int said, int right, String verdict) {
    return 'Mijn oordeel, gemeten over $calls:\n\nIk was voor $said% zeker.\nIk had het goed in $right% van de gevallen.\n$verdict.\n\nHoe dichtbij kom jij?';
  }

  @override
  String get notifyDailyName => 'Dagelijkse kaarten';

  @override
  String get notifyDailyLine => 'Het seintje dat je vijf klaarstaan.';

  @override
  String get notifyVoiceName => 'Voorgelezen lessen';

  @override
  String get notifyVoiceLine => 'Wat er speelt, met de knoppen.';

  @override
  String get firstDaysTitle => 'Je eerste dagen';

  @override
  String get firstDaysBest => 'De beste kaart tot nu toe';

  @override
  String get firstOfferPlusLineAi =>
      'Alle vijf kaarten voor jou gekozen, elke cursus, boeken in 15 minuten en een assistent bij elke kaart.';

  @override
  String get skillsAskLine =>
      'In Ontdek vind je er kaarten en boeken voor. Je past het altijd aan in je profiel.';

  @override
  String get sixthCourseFree => 'Je eerste cursus is gratis.';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String pathChapterOf(int n, int total) {
    return 'Hoofdstuk $n van $total';
  }

  @override
  String pathStepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n stappen',
      one: '1 stap',
    );
    return '$_temp0';
  }

  @override
  String pathMoreSteps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n stappen',
      one: 'Nog 1 stap',
    );
    return '$_temp0';
  }

  @override
  String pathQuestionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vragen',
      one: '1 vraag',
    );
    return '$_temp0';
  }

  @override
  String get pathCheck => 'Test jezelf';

  @override
  String get pathWalked => 'Je hebt dit pad afgerond.';

  @override
  String get pathFreeNote => 'De eerste stap van elk pad is gratis.';

  @override
  String get pathOpenAll => 'Open alle paden';

  @override
  String get pathStepDone => 'Stap klaar.';

  @override
  String get pathChapterDone => 'Hoofdstuk klaar.';

  @override
  String get pathBack => 'Terug naar het pad';

  @override
  String pathStepMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nog $n kaarten in deze stap',
      one: 'Nog één kaart in deze stap',
    );
    return '$_temp0';
  }

  @override
  String get pathStepMoreLine =>
      'Met Astute+ is elk pad van jou, van de eerste stap tot de laatste.';

  @override
  String get pathCheckAll => 'Alles is blijven hangen.';

  @override
  String get pathCheckMost => 'Het meeste is blijven hangen.';

  @override
  String get pathCheckSome =>
      'Een deel is weggeglipt. Lees het hoofdstuk nog eens en probeer andere vragen.';

  @override
  String get pathCheckAgain => 'Probeer andere vragen';

  @override
  String get yourPaths => 'Jouw paden';

  @override
  String get everyPath => 'Alle paden';

  @override
  String get booksAndCourses => 'Boeken & cursussen';

  @override
  String get craftingFive => 'Je eerste vijf worden gekozen…';

  @override
  String get giftEndRight => 'antwoorden goed';

  @override
  String giftEndSubjects(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'vakken',
      one: 'vak',
    );
    return '$_temp0';
  }

  @override
  String get giftLossBooks =>
      'De gratis boeken van de week en je eerste cursus. De andere blijven bij Astute+.';

  @override
  String get topTenTitle => 'De top tien van Astute';

  @override
  String get topTenLine => 'De tien die we een vriend eerst laten zien.';

  @override
  String get topTenLineMonday =>
      'De tien die we een vriend laten zien. Elke maandag nieuw.';

  @override
  String get topTenAllRead => 'Alle tien gelezen.';

  @override
  String get topTenAllReadMonday => 'Alle tien gelezen. Maandag tien nieuwe.';

  @override
  String dailyTomorrow(String what) {
    return 'Morgen: $what';
  }

  @override
  String pathFirst(String step) {
    return 'Eerst $step.';
  }

  @override
  String get pathFirstLine =>
      'Met het gratis abonnement gaat elke stap open als je de vorige af hebt. Met Astute+ kun je vooruit springen.';

  @override
  String get pathSkipAhead => 'Spring vooruit met Astute+';

  @override
  String get booksOfTheWeek => 'Boeken van de week';

  @override
  String get booksNewMonday => 'Elke maandag nieuwe';

  @override
  String threeGotWrong(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said van de $of hadden het fout',
      zero: 'Alle anderen hadden het ook goed',
    );
    return '$_temp0';
  }

  @override
  String threeGotWrongToo(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said van de $of hadden het ook fout',
      zero: 'Alle anderen hadden het goed',
    );
    return '$_temp0';
  }

  @override
  String threeCloserThan(int beaten, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      beaten,
      locale: localeName,
      other: 'Dichterbij dan $said van de $of',
      zero: 'Alle anderen zaten dichterbij',
    );
    return '$_temp0';
  }

  @override
  String get threeAmongFirst => 'Je bent vandaag een van de eersten';

  @override
  String get widgetStreakTitle => 'Dagen op rij';

  @override
  String get nudgeAnswerTitle => 'Het antwoord is er';

  @override
  String get trialEndEyebrow => 'Je gratis dagen zijn voorbij';

  @override
  String courseNextIn(String subject) {
    return 'Hierna in $subject';
  }

  @override
  String get courseAnother => 'Een andere kiezen';

  @override
  String get pathLabel => 'Pad';

  @override
  String chaptersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n hoofdstukken',
      one: '1 hoofdstuk',
    );
    return '$_temp0';
  }

  @override
  String pathStepOf(int at, int of) {
    return 'Stap $at van $of';
  }

  @override
  String get pathNextStep => 'Volgende stap';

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
  String get startReadySilent => 'Uit';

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
  String get pathWhole => 'Het hele pad';

  @override
  String get pathWhereYouAre => 'Terug naar waar je bent';

  @override
  String get pathNextTopic => 'Volgend onderwerp';

  @override
  String pathTopicOf(int n, int total) {
    return 'Onderwerp $n van $total';
  }

  @override
  String get lessonDraft => 'Deze les wordt nog geschreven.';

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
