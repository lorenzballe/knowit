// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appName => 'Astute';

  @override
  String get plusName => 'Astute+';

  @override
  String get tabToday => 'Heute';

  @override
  String get tabExplore => 'Entdecken';

  @override
  String get tabProfile => 'Profil';

  @override
  String couldNotSignInCarryOn(String label) {
    return 'Anmeldung mit $label fehlgeschlagen. Du kannst ohne Konto weitermachen.';
  }

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get freezeKeptStreak => 'Ein Joker hat die Serie gerettet';

  @override
  String countWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'eine',
      '2': 'zwei',
      '3': 'drei',
      '4': 'vier',
      '5': 'fünf',
      '6': 'sechs',
      '7': 'sieben',
      '8': 'acht',
      '9': 'neun',
      '10': 'zehn',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String dayTitle(int n) {
    return 'Tag $n';
  }

  @override
  String shelfEyebrow(String word) {
    return 'DIE $word VON HEUTE';
  }

  @override
  String get tapToFlip => 'TIPPEN ZUM UMDREHEN';

  @override
  String get shareThisCard => 'Diese Karte teilen';

  @override
  String get removeFromSaved => 'Aus Behalten entfernen';

  @override
  String get saveThisPill => 'Diese Karte behalten';

  @override
  String get shareThisPill => 'Diese Karte teilen';

  @override
  String get share => 'Teilen';

  @override
  String cardOf(int k, int n) {
    return 'Karte $k von $n';
  }

  @override
  String tomorrowsFiveOpenIn(String when) {
    return 'Die fünf von morgen · in $when';
  }

  @override
  String topicOpensTomorrow(String topic, String when) {
    return 'Morgen: $topic · in $when';
  }

  @override
  String get exploreTodaysBest => 'Das Beste von heute entdecken';

  @override
  String magicUnlock(int days) {
    return '$days Tage gratis testen';
  }

  @override
  String get getPlus => 'Astute+ holen';

  @override
  String nothingInYet(String subject) {
    return 'Noch nichts in $subject.';
  }

  @override
  String get here => 'diesem Bereich';

  @override
  String get todaysShelf => 'Das Regal von heute';

  @override
  String get sameForEveryone => 'Für alle gleich, und nur heute';

  @override
  String becauseSitsAtFull(String name) {
    return 'Weil $name ganz oben steht';
  }

  @override
  String get olderFromTurnedUp =>
      'Ältere Karten aus den Fächern, die du hochgedreht hast';

  @override
  String moreOn(String name) {
    return 'Mehr zu $name';
  }

  @override
  String get subjectReadMost => 'Das Fach, von dem du am meisten gelesen hast';

  @override
  String monthOf(String name) {
    return 'Ein Monat $name';
  }

  @override
  String get somewhereToStart => 'Ein Anfang, der nicht heute ist';

  @override
  String get searchEveryCard => 'Alle Karten durchsuchen';

  @override
  String nothingForYet(String query) {
    return 'Noch nichts für „$query“.';
  }

  @override
  String matching(int n) {
    return '$n Treffer';
  }

  @override
  String get all => 'Alle';

  @override
  String get theArchive => 'Das Archiv';

  @override
  String results(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Ergebnisse',
      one: '1 Ergebnis',
    );
    return '$_temp0';
  }

  @override
  String cardsTapADay(int n) {
    return '$n Karten. Tippe auf einen Tag, um ihn zu öffnen.';
  }

  @override
  String get whatYouHaveCovered => 'Was du abgedeckt hast';

  @override
  String searchNCards(int n) {
    return '$n Karten durchsuchen';
  }

  @override
  String get cancel => 'Abbrechen';

  @override
  String nCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten',
      one: '1 Karte',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => 'Gestern';

  @override
  String get noPillsMatchFilter => 'Noch keine Karte passt zu diesem Filter.';

  @override
  String nothingForTryTopic(String query) {
    return 'Nichts für „$query“. Versuch es mit einem Fach.';
  }

  @override
  String get saved => 'Behalten';

  @override
  String get removedFromSaved => 'Aus Behalten entfernt.';

  @override
  String get undo => 'Rückgängig';

  @override
  String get nothingKeptYet => 'Noch nichts behalten';

  @override
  String nInTopic(int n, String topic) {
    return '$n in $topic';
  }

  @override
  String get keepTheOnesYoullUse => 'Behalte die, die du wirklich brauchst';

  @override
  String get backToTodaysFive => 'Zurück zu den Fünf von heute';

  @override
  String get archive => 'Archiv';

  @override
  String get yourWeek => 'Deine Woche';

  @override
  String get nothingThisWeekYet =>
      'Diese Woche noch nichts. Fünf Karten starten sie.';

  @override
  String keptDaysOfSeven(int days) {
    return 'Geschafft — $days von sieben Tagen.';
  }

  @override
  String daysOfSevenFiveKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days von sieben Tagen.',
      one: '1 von sieben Tagen.',
    );
    return '$_temp0 Fünf halten die Woche.';
  }

  @override
  String get howSureAgainstHowRight => 'Wie sicher, gegen wie richtig';

  @override
  String get sureAndWrong => 'Sicher, und falsch';

  @override
  String get worthGoingBackTo =>
      'Die, zu denen es sich zurückzugehen lohnt. Bei etwas falsch zu liegen, dessen man sich sicher war, ist der einzige günstige Weg herauszufinden, was man wirklich glaubt.';

  @override
  String get whereThisIsGoing => 'Wohin das führt';

  @override
  String ofNRight(int n) {
    return 'von $n richtig';
  }

  @override
  String get sayHowSureOnMore =>
      'Sag bei ein paar weiteren, wie sicher du bist, und die App sagt dir, was diese Sicherheit wert ist.';

  @override
  String confidenceOff(int gap) {
    return 'Deine Sicherheit lag $gap Punkte neben dem, was du wirklich wusstest.';
  }

  @override
  String confidenceClosing(int gap, int before) {
    return 'Deine Sicherheit lag $gap Punkte daneben, gegenüber $before letzte Woche. Die Lücke schließt sich.';
  }

  @override
  String confidenceOpened(int gap, int before) {
    return 'Deine Sicherheit lag $gap Punkte daneben, gegenüber $before letzte Woche. Die Lücke ist größer geworden.';
  }

  @override
  String nextRung(String name) {
    return 'Als Nächstes: $name';
  }

  @override
  String youSaidPercentSure(int n) {
    return 'Du warst dir zu $n % sicher';
  }

  @override
  String rungName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Tag eins',
      'reading': 'Lesen',
      'answering': 'Antworten',
      'saying_how_sure': 'Sicherheit nennen',
      'calibrated': 'Kalibriert',
      'holding': 'Behalten',
      'sharp': 'Scharf',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String rungClaim(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Hier fängt jeder an.',
      'reading': 'Die Gewohnheit hat begonnen.',
      'answering': 'Du legst dich fest, bevor du die Karte umdrehst.',
      'saying_how_sure': 'Du gibst dem, was du zu wissen glaubst, eine Zahl.',
      'calibrated': 'Was du zu wissen sagst, weißt du.',
      'holding': 'Es bleibt Wochen später noch bei dir.',
      'sharp':
          'Sicher, wenn du es sein solltest, und richtig, wenn du es bist.',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String stepRead(int n) {
    return 'noch $n Karten lesen';
  }

  @override
  String stepAnswer(int n) {
    return 'noch $n Karten beantworten';
  }

  @override
  String stepJudge(int n) {
    return 'noch $n Antworten mit deiner Sicherheit';
  }

  @override
  String stepHold(int n) {
    return 'noch $n Karten behalten';
  }

  @override
  String stepGap(int gap, int target) {
    return 'deine Sicherheit liegt $gap Punkte daneben — $target reichen';
  }

  @override
  String stepBeforeJudged(int n) {
    return 'noch $n Antworten, bevor die App deine Sicherheit beurteilt';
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
      'curiosity': 'Neugier',
      'observation': 'Aufmerksamkeit',
      'method': 'Methode',
      'judgement': 'Urteilskraft',
      'insight': 'Einsicht',
      'discernment': 'Weitblick',
      'acumen': 'Scharfsinn',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get levelUpTitle => 'Neues Level';

  @override
  String levelUpGain(String skill, String n) {
    return 'Dein größter Zuwachs diese Woche: $skill, $n';
  }

  @override
  String levelUpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Antworten bisher.',
      one: 'Eine Antwort bisher.',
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
      other: 'Noch $n Punkte bis $level',
      one: 'Noch 1 Punkt bis $level',
    );
    return '$_temp0';
  }

  @override
  String levelAnswersTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Antworten bis $level',
      one: 'Noch 1 Antwort bis $level',
    );
    return '$_temp0';
  }

  @override
  String get levelTop => 'Das höchste Level';

  @override
  String get levelShareTitle => 'Teile dein Level';

  @override
  String get signOutQuestion => 'Abmelden?';

  @override
  String get signOutBody =>
      'Serie, behaltene Karten und Bilanz bleiben in deinem Konto. Das hier löscht sie von diesem Gerät.';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deletingAccount => 'Dein Konto wird gelöscht…';

  @override
  String get deleteAccountQuestion => 'Dein Konto löschen?';

  @override
  String deleteAccountBody(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Ein Abo verwaltest du in den App-Store-Einstellungen.',
      'google':
          'Ein Abo verwaltest du in Google Play unter „Zahlungen & Abos“.',
      'other': 'Ein Abo verwaltest du in dem Store, in dem du es abgeschlossen hast.',
    });
    return 'Dein Konto und seine Sicherung werden endgültig gelöscht, und dieses Gerät beginnt wieder von vorn. Astute+ wird dadurch nicht gekündigt: $_temp0';
  }

  @override
  String get deleteAccountConfirm => 'Endgültig löschen';

  @override
  String get accountDeleted => 'Dein Konto wurde gelöscht.';

  @override
  String get couldNotDeleteAccount =>
      'Das Konto konnte nicht gelöscht werden. Versuch es gleich noch einmal.';

  @override
  String get signOut => 'Abmelden';

  @override
  String get signedInRecordOnAccount =>
      'Angemeldet. Serie und Bilanz liegen jetzt in deinem Konto.';

  @override
  String couldNotSignInWith(String label) {
    return 'Anmeldung mit $label fehlgeschlagen.';
  }

  @override
  String get signInNotAvailableBuild =>
      'Anmelden ist in dieser Version nicht verfügbar.';

  @override
  String get startOverQuestion => 'Von vorn anfangen?';

  @override
  String get startOverBody =>
      'Löscht alles auf diesem Gerät — Serie, behaltene Karten, Antworten, deine Urteilsbilanz, Fächer und Tarif — und öffnet die Einführung neu.';

  @override
  String get wipeIt => 'Löschen';

  @override
  String get yourRecord => 'Deine Bilanz';

  @override
  String get profileTodayFive => 'Die fünf von heute';

  @override
  String profileTodayOf(int read, int of) {
    return '$read von $of';
  }

  @override
  String profileTodayToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n zu lesen',
      one: '1 zu lesen',
    );
    return '$_temp0';
  }

  @override
  String get profileJourneyScores => 'Alle deine Punktzahlen, Woche für Woche';

  @override
  String profileInARowLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tage in Folge',
      one: 'Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get profileWeekTitle => 'Letzte 7 Tage';

  @override
  String profileWeekPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Punkte',
      one: 'Punkt',
    );
    return '$_temp0';
  }

  @override
  String get appearance => 'Erscheinungsbild';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeSystem => 'System';

  @override
  String get yourTopics => 'Deine Fächer';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get howWellYouKnowYourself => 'Wie gut du dich kennst';

  @override
  String get journeyButtonLine =>
      'Dein Level, die Züge, die du immer wieder verpasst, deine Woche in Fragen';

  @override
  String get isTheGapClosing => 'Schließt sich die Lücke?';

  @override
  String get movesYouKeepMissing => 'Die Züge, die du immer wieder verpasst';

  @override
  String get dailyNudge => 'Täglicher Anstoß';

  @override
  String everyDayAt(String time) {
    return 'Jeden Tag um $time';
  }

  @override
  String get yourFivePillsBeforeCoffee =>
      'Deine 5 Karten, vor dem ersten Kaffee.';

  @override
  String get browserOnlySpeaksOpen =>
      'Ein Browser spricht nur, solange er offen ist — dafür braucht es die Handy-Version.';

  @override
  String get nudgeOff => 'Anstoß aus.';

  @override
  String nudgeOnEveryDayAt(String time) {
    return 'Anstoß an, jeden Tag um $time.';
  }

  @override
  String get nudgeOnSystemSaidNo =>
      'Anstoß an, aber das System hat abgelehnt. Schalte Benachrichtigungen für Astute in den Einstellungen ein.';

  @override
  String get nudgeOnNeedsPhone =>
      'Anstoß an. Die Zustellung braucht die Handy-Version.';

  @override
  String savedN(int n) {
    return 'Behalten · $n';
  }

  @override
  String get yourCards => 'Deine Karten';

  @override
  String get emptyLikedHint => 'Halte eine Karte gedrückt, die dir gefällt';

  @override
  String get emptySavedHint => 'Tippe auf das Lesezeichen einer Karte';

  @override
  String get lastSevenDays => 'Letzte 7 Tage';

  @override
  String get accountSection => 'Konto';

  @override
  String get aboutSection => 'Info';

  @override
  String get manageSubscription => 'Abo verwalten';

  @override
  String get howPillsAreWritten => 'Wie wir die Karten schreiben';

  @override
  String get howTitle => 'Jede Karte hier schreibt ein KI-Modell.';

  @override
  String get howIntro =>
      'Wir sagen es lieber gleich, als dass du es selbst herausfindest. So kommt eine Karte zu dir.';

  @override
  String get howStep1Title => 'Mit KI geschrieben';

  @override
  String get howStep1Line =>
      'Jede Karte folgt einer Vorgabe: eine Frage, die sich lohnt, eine Antwort, die sagt warum, und ein Denkzug, den du wieder nutzen kannst.';

  @override
  String get howStep2Title => 'Mit Quellen, dann kritisch gelesen';

  @override
  String get howStep2Line =>
      'Jede Karte nennt, woher ihre Fakten stammen, und drei von vier führen mit einem Tippen zum Original, damit du selbst nachprüfen kannst. Die meisten liest ein zweites Modell als Kritiker, und was es nicht bestätigen kann, kommt auf eine Liste, die ein Mensch prüft. Diese Liste ist noch nicht leer.';

  @override
  String get howStep3Title => 'Fünf, jeden Morgen ausgeteilt';

  @override
  String get howStep3Line =>
      'Aus den Fächern, die du gewählt hast, Karten, die du noch nicht gelesen hast. Eine, die du richtig hattest, kommt später wieder, um zu sehen, ob sie sitzt.';

  @override
  String get howStep4Title => 'Ehrlich gehalten von den Lesern';

  @override
  String get howStep4Line =>
      'Wenn genug Leser sagen, dass eine Karte falsch ist, wird sie nicht mehr ausgeteilt, bis ein Mensch sie geprüft hat.';

  @override
  String get howReportTitle => 'Einen Fehler gefunden?';

  @override
  String get howReportLine =>
      'Tippe auf das Fähnchen neben der Quelle einer Karte, um sie zu melden.';

  @override
  String get howFoot =>
      'Wir lesen jede Meldung, und wir korrigieren eine Karte lieber, als sie zu verteidigen.';

  @override
  String get howCoverCredit =>
      'Buchcover über Open Library, © der jeweiligen Verlage.';

  @override
  String get signingIn => 'Anmeldung…';

  @override
  String get signInWithApple => 'Mit Apple anmelden';

  @override
  String get signInWithGoogle => 'Mit Google anmelden';

  @override
  String acrossNAnswersHowSure(int n) {
    return 'Bei $n Antworten hast du gesagt, wie sicher du warst. So ist es ausgegangen.';
  }

  @override
  String get perfectlyCalibratedLine =>
      'Wer perfekt kalibriert ist, hat in 70 % der Fälle recht, wenn er 70 % sagt.';

  @override
  String get notEnoughAnswersYet => 'Noch nicht genug Antworten';

  @override
  String get confidenceMatchesAccuracy =>
      'Deine Sicherheit deckt sich mit deiner Trefferquote';

  @override
  String overconfidentBy(int points) {
    return 'Du bist um $points Punkte zu sicher';
  }

  @override
  String underconfidentBy(int points) {
    return 'Du bist um $points Punkte zu unsicher';
  }

  @override
  String saidPercent(int n) {
    return 'Gesagt: $n %';
  }

  @override
  String rightPercentOf(int pct, int right, int count) {
    return 'richtig: $pct % ($right von $count)';
  }

  @override
  String moreOfThisToCome(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'noch $n Kontexte dazu kommen',
      one: 'noch 1 Kontext dazu kommt',
    );
    return '$_temp0';
  }

  @override
  String get seeEveryPrincipleWithPlus =>
      'Jedes Prinzip sehen, mit Astute plus';

  @override
  String moreBeingTracked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weitere werden verfolgt',
      one: '1 weiteres wird verfolgt',
    );
    return '$_temp0';
  }

  @override
  String get shareMyRecord => 'Meine Bilanz teilen';

  @override
  String lastCallsAgainstFirst(int n) {
    return 'Deine letzten $n Urteile, gegen deine ersten $n';
  }

  @override
  String closedByPoints(int n) {
    return 'Um $n Punkte geschlossen';
  }

  @override
  String openedByPoints(int n) {
    return 'Um $n Punkte geöffnet';
  }

  @override
  String get holdingSteady => 'Bleibt gleich';

  @override
  String get measurementRunningPlus =>
      'Die Messung läuft. Astute+ zeigt dir, in welche Richtung.';

  @override
  String firstN(int n) {
    return 'Erste $n';
  }

  @override
  String lastN(int n) {
    return 'Letzte $n';
  }

  @override
  String get trackingMoreClosely =>
      'Deine Sicherheit folgt deiner Trefferquote enger als vorher.';

  @override
  String get distanceHasGrown =>
      'Der Abstand ist gewachsen. Es lohnt sich, vor dem Festlegen langsamer zu werden.';

  @override
  String get noRealMovementYet =>
      'Noch keine echte Bewegung. Das dauert Wochen, nicht Tage.';

  @override
  String get seeWhichWay => 'RICHTUNG ANSEHEN';

  @override
  String get spotOn => 'genau';

  @override
  String pointsOver(int n) {
    return '$n zu viel';
  }

  @override
  String pointsUnder(int n) {
    return '$n zu wenig';
  }

  @override
  String get plusNameCaps => 'ASTUTE+';

  @override
  String trialDaysFree(int days) {
    return '$days Tage gratis';
  }

  @override
  String get seeThePlans => 'Tarife ansehen';

  @override
  String get recordStartsToday => 'Deine Bilanz beginnt heute.';

  @override
  String dayWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String pillReadWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Karten gelesen',
      one: 'Karte gelesen',
    );
    return '$_temp0';
  }

  @override
  String nPillsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten gelesen',
      one: '1 Karte gelesen',
    );
    return '$_temp0';
  }

  @override
  String nWeeksKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Wochen geschafft',
      one: '1 Woche geschafft',
    );
    return '$_temp0';
  }

  @override
  String nComingBack(int n) {
    return '$n kommen zurück';
  }

  @override
  String nFreezesInHand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Joker übrig',
      one: '1 Joker übrig',
    );
    return '$_temp0';
  }

  @override
  String get freePlan => 'Gratis-Tarif';

  @override
  String get welcomeBack => 'Willkommen zurück';

  @override
  String get comebackTitle => 'Schön, dass du wieder da bist.';

  @override
  String get comebackStillYours => 'Das bleibt dir';

  @override
  String bestStreakStillRecord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage sind',
      one: 'Ein Tag ist',
    );
    return '$_temp0 weiterhin dein Rekord. Lies die fünf von heute und der Zähler beginnt wieder bei eins.';
  }

  @override
  String stillMostKeptTopic(String topic) {
    return '$topic ist noch immer dein meistbehaltenes Fach';
  }

  @override
  String cardsDueBackToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten, die du richtig hattest, kommen heute zurück',
      one: '1 Karte, die du richtig hattest, kommt heute zurück',
    );
    return '$_temp0';
  }

  @override
  String get startAgainWithTodaysFive => 'Mit den fünf von heute neu starten';

  @override
  String moveMyReminderTo(String time) {
    return 'Erinnerung auf $time verschieben';
  }

  @override
  String dailyNudgeMovedTo(String time) {
    return 'Täglicher Anstoß auf $time verschoben.';
  }

  @override
  String get reminderAskTitle => 'Wann sollen wir dich erinnern?';

  @override
  String get reminderAskLine =>
      'Eine Benachrichtigung am Tag, mit einer Frage aus deinen Karten.';

  @override
  String get reminderAskTrialLine =>
      'Wir erinnern dich zwei Tage, bevor deine Testphase endet.';

  @override
  String get reminderAskMorning => 'Morgens';

  @override
  String get reminderAskLunch => 'Mittags';

  @override
  String get reminderAskEvening => 'Abends';

  @override
  String get reminderAskOther => 'Andere Uhrzeit';

  @override
  String get reminderAskPick => 'Du wählst';

  @override
  String get reminderAskUsual => 'Wann du meistens liest';

  @override
  String get reminderAskYes => 'Erinnere mich';

  @override
  String get reminderAskNotNow => 'Nicht jetzt';

  @override
  String get placeAskTitle => 'Karten über deinen Wohnort';

  @override
  String get placeAskLine =>
      'Ab und zu teilt Astute dir eine Karte über den Ort aus, an dem du lebst — seine Geschichte, seine Wissenschaft, seine Überraschungen.';

  @override
  String get placeOnlyCity =>
      'Gespeichert wird nur deine Stadt, nie dein genauer Standort.';

  @override
  String get placeAskPreviewLine => 'In deiner Nähe · Modena';

  @override
  String get placeAskPreviewQuestion =>
      'Die Ghirlandina steht schief. Wie sehr?';

  @override
  String get placeAskYes => 'Meinen Standort verwenden';

  @override
  String get placeAskNotNow => 'Nicht jetzt';

  @override
  String get placeRowTitle => 'Wo du lebst';

  @override
  String get placeRowOff => 'Aus';

  @override
  String get placeRowOffLine =>
      'Schalte es ein, um Karten über deinen Wohnort zu bekommen.';

  @override
  String get placeSwitchOn => 'Einschalten';

  @override
  String get placeUseNow => 'Standort jetzt verwenden';

  @override
  String get placeRemove => 'Entfernen';

  @override
  String placeSetTo(String place) {
    return 'Wo du lebst: $place';
  }

  @override
  String get placeRemoved =>
      'Entfernt. Astute speichert nicht mehr, wo du lebst.';

  @override
  String get placeNotFound =>
      'Gerade ließ sich nicht feststellen, wo du bist. Astute versucht es an einem anderen Tag noch einmal.';

  @override
  String get placeDeniedNote =>
      'Kein Problem. Du kannst es jederzeit im Profil einschalten.';

  @override
  String get placeServicesOff =>
      'Die Ortungsdienste sind auf diesem Telefon aus. Schalte sie in den Einstellungen ein und versuch es noch einmal.';

  @override
  String get placeNotHere => 'Dieses Gerät kann nicht sagen, wo du bist.';

  @override
  String get notifSettingsTitle => 'Mitteilungen für Astute ausgeschaltet';

  @override
  String get notifSettingsBody =>
      'Dein Handy fragt nur einmal. Erlaube Mitteilungen in den Einstellungen, dann kommen deine fünf jeden Tag.';

  @override
  String get placeSettingsTitle => 'Standort für Astute ausgeschaltet';

  @override
  String get placeSettingsBody =>
      'Für Karten über deinen Wohnort erlaube Astute in den Einstellungen, deinen Standort zu verwenden. Gespeichert wird nur deine Stadt.';

  @override
  String get placeSettingsOpen => 'Einstellungen öffnen';

  @override
  String trialWarningTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Deine Astute+-Testphase endet in $days Tagen.',
      one: 'Deine Astute+-Testphase endet morgen.',
      zero: 'Deine Astute+-Testphase endet heute.',
    );
    return '$_temp0';
  }

  @override
  String trialWarningBody(String date, String price, String path) {
    return 'Am $date beginnt dein Jahr für $price. Um weiterzumachen, musst du nichts tun. Zum Kündigen: $path.';
  }

  @override
  String trialEndsNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Deine Testphase endet in $days Tagen',
      one: 'Deine Testphase endet morgen',
      zero: 'Deine Testphase endet heute',
    );
    return '$_temp0';
  }

  @override
  String get trialNoticeManage => 'Verwalten';

  @override
  String subjectsInTheMix(int n, int total) {
    return '$n von $total Fächern im Mix';
  }

  @override
  String get mixLeaveOut => 'Weglassen';

  @override
  String get mixPutBack => 'Wieder rein';

  @override
  String get lovesTitle => 'Wähl die drei, die du liebst';

  @override
  String get lovesLine => 'Du kannst sie jederzeit im Profil ändern.';

  @override
  String lovesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n von 3',
      zero: 'Tippe bis zu drei an',
    );
    return '$_temp0';
  }

  @override
  String get skipsTitle => 'Willst du etwas auslassen?';

  @override
  String skipsFull(int n) {
    return 'Höchstens $n: Tippe eins an, um es zurückzuholen.';
  }

  @override
  String get lovesFull => 'Höchstens drei: Tippe eins an, um es loszulassen.';

  @override
  String get lovesProfileTitle => 'Fächer, die du liebst';

  @override
  String get lovesProfileNone =>
      'Noch keine. Wähl bis zu drei, dann kommen sie öfter.';

  @override
  String get lovesEditLine =>
      'Bis zu drei. Sie kommen öfter unter deinen fünf.';

  @override
  String get next => 'Weiter';

  @override
  String get whatShouldWeTalkAbout => 'Worüber reden wir?';

  @override
  String get fivePillsADayPick =>
      'Fünf Karten am Tag, jeden Morgen neue. Wähl die Fächer für deinen Mix — du kannst sie später ändern.';

  @override
  String startWithNTopics(int n) {
    return 'Mit $n Fächern starten';
  }

  @override
  String saveNTopics(int n) {
    return '$n Fächer speichern';
  }

  @override
  String pickAtLeastN(int n) {
    return 'Wähl mindestens $n';
  }

  @override
  String get swipeToSeeMore => 'Wischen für mehr';

  @override
  String get introFiveTitle => 'Fünf Karten am Tag';

  @override
  String get introFiveLine =>
      'Antworte, sag, wie sicuro du bist, und sieh, ob du richtig lagst.';

  @override
  String get introSureTitle => 'Sag, wie sicher du bist';

  @override
  String get introSureLine =>
      'Astute zeigt dir, wie oft du recht hast, wenn du dir so sicher bist.';

  @override
  String get introSourceTitle => 'Jede Karte nennt ihre Quelle';

  @override
  String get introSourceLine =>
      'Die Karten sind mit KI geschrieben. So prüfen wir sie.';

  @override
  String get tagline =>
      'Versteh das Warum der Dinge und wie weit du deinem Wissen trauen kannst';

  @override
  String get continueWithApple => 'Weiter mit Apple';

  @override
  String get continueWithGoogle => 'Weiter mit Google';

  @override
  String get startReading => 'Loslegen';

  @override
  String get haveAnAccount => 'Schon ein Konto?';

  @override
  String get signInLink => 'Anmelden';

  @override
  String get signInWelcomeTitle => 'Willkommen zurück';

  @override
  String get signInWelcomeLine =>
      'Melde dich an, und deine Serie, deine behaltenen Karten und deine Bilanz kommen mit.';

  @override
  String get keepStreakOnNewPhone => 'Deine Serie aufs neue Handy mitnehmen';

  @override
  String get keepStreakTitle => 'Behalte deine Serie';

  @override
  String get keepStreakLine =>
      'Melde dich an, und ein neues Handy macht da weiter, wo dieses aufhört: deine Serie, deine behaltenen Karten, deine Bilanz.';

  @override
  String get signInNotNow => 'Nicht jetzt';

  @override
  String subjectName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'thinking': 'Denken',
      'science': 'Wissenschaft',
      'maths': 'Mathematik',
      'space': 'Weltraum',
      'psychology': 'Psychologie',
      'economics': 'Wirtschaft',
      'technology': 'Technik',
      'history': 'Geschichte',
      'human_body': 'Körper',
      'philosophy': 'Philosophie',
      'pop_culture': 'Popkultur',
      'nature': 'Natur',
      'language': 'Sprache',
      'weird_facts': 'Kurioses',
      'sport': 'Sport',
      'cinema': 'Kino',
      'music': 'Musik',
      'art': 'Kunst',
      'medicine': 'Medizin',
      'food': 'Essen',
      'life': 'Leben',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get cardsInEnglishNote =>
      'Die Karten sind vorerst auf Englisch; die App spricht deine Sprache.';

  @override
  String termsLine(String terms, String privacy) {
    return 'Indem du fortfährst, akzeptierst du unsere $terms und $privacy';
  }

  @override
  String get termsLineTerms => 'Nutzungsbedingungen';

  @override
  String get termsLinePrivacy => 'Datenschutzerklärung';

  @override
  String get skip => 'Überspringen';

  @override
  String get barMoveCaps => 'ZUM MITNEHMEN';

  @override
  String get widgetFootPlain => 'Fünf Karten, zwei Minuten.';

  @override
  String widgetFootStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage in Serie',
      one: '1 Tag in Serie',
    );
    return '$_temp0';
  }

  @override
  String get widgetFootDone => 'Für heute erledigt';

  @override
  String get widgetStreakStart =>
      'Lies die fünf von heute, um eine Serie zu starten.';

  @override
  String get widgetFiveTitle => 'Die fünf von heute';

  @override
  String widgetFiveRead(int n) {
    return '$n von 5 gelesen';
  }

  @override
  String get widgetFiveDone => 'Alle fünf gelesen';

  @override
  String get widgetFiveWaiting => 'Fünf neue Karten warten';

  @override
  String get widgetShelfTitle => 'Entdecken';

  @override
  String get widgetShelfFrom => 'Aus Entdecken';

  @override
  String get dayStreakCaps => 'TAGE IN SERIE';

  @override
  String sourceLabel(String source) {
    return 'Quelle · $source';
  }

  @override
  String sourceLabelKind(String kind, String source) {
    return '$kind · $source';
  }

  @override
  String deeperFootLabel(String source) {
    return 'Tiefer gehen. Quelle: $source';
  }

  @override
  String get sourceKindPaper => 'Studie';

  @override
  String get sourceKindBook => 'Buch';

  @override
  String get sourceKindInstitution => 'Institution';

  @override
  String get sourceKindDocument => 'Dokument';

  @override
  String get sourceKindData => 'Daten';

  @override
  String get sourceKindReference => 'Nachschlagewerk';

  @override
  String get sourceKindNews => 'Zeitung';

  @override
  String get sourceKindCompany => 'Firmenangabe';

  @override
  String get sourceKindStandard => 'Norm';

  @override
  String get sourceKindArithmetic => 'Nachgerechnet';

  @override
  String get plusIsActive => 'ASTUTE+ IST AKTIV';

  @override
  String tryFreeThen(int days, String price, String suffix) {
    return '$days Tage gratis, dann $price$suffix';
  }

  @override
  String subscribeFor(String price, String suffix) {
    return 'Abonnieren für $price$suffix';
  }

  @override
  String get paywallRecordTitle => 'Sieh, wie viel du wirklich weißt.';

  @override
  String get paywallRecordMark => 'wirklich';

  @override
  String get paywallRecordLine =>
      'Wie sicher du bist gegen wie oft du richtigliegst, Woche für Woche.';

  @override
  String paywallRecordOver(int sure, int right) {
    return 'Du sagst $sure % sicher. Recht hast du zu $right %. Astute+ zeigt, ob sich die Lücke schließt.';
  }

  @override
  String paywallRecordUnder(int sure, int right) {
    return 'Du sagst $sure % sicher. Recht hast du zu $right %: Du weißt mehr, als du denkst.';
  }

  @override
  String paywallRecordEven(int sure, int right) {
    return 'Du sagst $sure % sicher. Recht hast du zu $right %: fast gleich. Astute+ zeigt, ob es so bleibt.';
  }

  @override
  String get paywallOutcomeTitle => 'Lass dich von niemandem reinlegen.';

  @override
  String get paywallOutcomeMark => 'reinlegen.';

  @override
  String get paywallOutcomeLine =>
      'Fünf für dich ausgesucht. Was du verfehlst, kommt wieder.';

  @override
  String get paywallFiveTitle => 'Alle fünf, deine.';

  @override
  String get paywallFiveMark => 'deine.';

  @override
  String get paywallReadTitle => 'Was du gelesen hast, Tag für Tag.';

  @override
  String get paywallReadMark => 'Tag für Tag.';

  @override
  String get paywallReadLine =>
      'Gratis die letzten sieben Tage. Mit Astute+ alle.';

  @override
  String get perkGapTitle => 'Die Lücke, Woche für Woche';

  @override
  String get perkGapLine =>
      'Deine Reise, Woche für Woche: wie sicher gegen wie richtig, und die Züge, die du immer wieder verpasst.';

  @override
  String get perkOwnFiveTitle => 'Alle fünf für dich ausgesucht';

  @override
  String get perkOwnFiveLine =>
      'Jeden Tag, auf deinem Niveau, und was du falsch hast, kommt wieder.';

  @override
  String get perkReadTitle => 'Jeder Tag, den du gelesen hast';

  @override
  String get perkReadLine =>
      'Deine letzten Tage mit ihren fünf Karten, jederzeit wieder zu öffnen.';

  @override
  String get perkAskTitle => 'Ein KI-Assistent für jede Karte, auf Deutsch';

  @override
  String get perkAskLine => 'Dann prüft er dich an einem neuen Fall.';

  @override
  String get perkCoachTitle => 'Eine Notiz über dich, jede Woche';

  @override
  String get perkCoachLine =>
      'Du fragst, die KI schreibt: wo du danebenliegst, was du übst.';

  @override
  String get threeTitle => 'Die drei von heute';

  @override
  String threeStep(int n, int total) {
    return '$n von $total';
  }

  @override
  String get threeSame => 'Heute dieselben drei für alle. Etwa eine Minute.';

  @override
  String threeYouSaid(String guess) {
    return 'Du hast $guess gesagt.';
  }

  @override
  String threePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n Punkte',
      one: '+1 Punkt',
      zero: 'Keine Punkte',
    );
    return '$_temp0';
  }

  @override
  String get threeNext => 'Weiter';

  @override
  String get threeSeeScore => 'Zum Ergebnis';

  @override
  String get threeDone => 'Die drei von heute · fertig';

  @override
  String get threeYou => 'Du';

  @override
  String whyMissing(String move) {
    return 'Ein Denkschritt, der dir oft entgeht: $move';
  }

  @override
  String whyMoveAgain(String move) {
    return '$move, zurück in einem neuen Fall';
  }

  @override
  String get whyAgain => 'Zurück für einen zweiten Blick';

  @override
  String whyGoal(String goal) {
    return 'Für dein Ziel: $goal';
  }

  @override
  String whyLiked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Wie $n Karten, die dir gefielen',
      one: 'Wie eine Karte, die dir gefiel',
    );
    return '$_temp0';
  }

  @override
  String whyHard(String subject) {
    return 'Eine schwere: In $subject bist du stark';
  }

  @override
  String whyLevel(String subject) {
    return 'Auf deinem Niveau in $subject';
  }

  @override
  String whyGentle(String subject) {
    return 'Ein leichter Einstieg in $subject';
  }

  @override
  String whyYourSubject(String subject) {
    return 'Aus $subject, einem deiner Fächer';
  }

  @override
  String get whyRandom => 'Zufällig aus deinen Fächern gezogen';

  @override
  String get whyTitle => 'Warum diese Karte';

  @override
  String whyTrains(String move) {
    return 'Sie trainiert: $move';
  }

  @override
  String whyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal getroffen.',
      one: 'Einmal getroffen.',
    );
    return '$_temp0';
  }

  @override
  String whyRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal richtig.',
      one: 'Einmal richtig.',
      zero: 'Noch nie richtig.',
    );
    return '$_temp0';
  }

  @override
  String whyLevelRow(String subject) {
    return 'Dein Niveau in $subject';
  }

  @override
  String whyLevelWord(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'starting': 'Am Anfang',
      'some': 'Auf dem Weg',
      'strong': 'Stark',
      'other': 'Auf dem Weg',
    });
    return '$_temp0';
  }

  @override
  String get whyLastMetRow => 'Zuletzt dieser Denkschritt';

  @override
  String whyDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Vor $n Tagen',
      one: 'Gestern',
      zero: 'Heute',
    );
    return '$_temp0';
  }

  @override
  String get whyGoalRow => 'Dein Ziel';

  @override
  String get whyLikedRow => 'Ähnliche Karten, die dir gefielen';

  @override
  String get whyRandomLine =>
      'Im kostenlosen Plan wird ein Teil jedes Tages zufällig aus den Fächern gezogen, die du behalten hast.';

  @override
  String get whyPlusLine =>
      'Mit Astute+ werden alle fünf für dich ausgewählt: auf deinem Niveau, nach deinem Geschmack, und die Denkschritte, die dir entgehen, kommen wieder.';

  @override
  String get whyMakeMine => 'Alle fünf für mich';

  @override
  String get whyMore => 'Mehr davon';

  @override
  String get whyMoreDone => 'Mehr davon, notiert';

  @override
  String get whyLess => 'Weniger';

  @override
  String get whyTune => 'Deinen Mix einstellen';

  @override
  String get searchTry => 'Probier mal';

  @override
  String get searchByNeed => 'Nach Bedarf';

  @override
  String get searchByKind => 'Nach Art';

  @override
  String kindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'play': 'Zum Spielen',
      'quiz': 'Quiz',
      'estimate': 'Schätzfragen',
      'debate': 'Debatten',
      'quick': 'Schnell gelesen',
      'other': 'Karten',
    });
    return '$_temp0';
  }

  @override
  String kindCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten',
      one: '1 Karte',
    );
    return '$_temp0';
  }

  @override
  String get areaUsefulFor => 'Hilft dir bei';

  @override
  String areaPaths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kurse · je zehn Karten',
      one: 'Ein Kurs · zehn Karten',
    );
    return '$_temp0';
  }

  @override
  String get areaMoves => 'Die Denkschritte, die du hier trainierst';

  @override
  String get areaMoreCards => 'Mehr Karten dazu';

  @override
  String get pathKicker => 'Kurs';

  @override
  String pathMeta(String subject, int n, int minutes) {
    return '$subject · $n Karten · etwa $minutes Min.';
  }

  @override
  String pathPartOf(int part, int parts) {
    return 'Level $part von $parts';
  }

  @override
  String pathTrains(String moves) {
    return 'Trainiert: $moves';
  }

  @override
  String pathReadOf(int n, int total) {
    return '$n von $total gelesen';
  }

  @override
  String get pathFreeTag => 'Gratis';

  @override
  String get pathStart => 'Kurs starten';

  @override
  String pathContinueAt(int n) {
    return 'Weiter · Karte $n';
  }

  @override
  String get pathContinue => 'Weiter';

  @override
  String get notesTitle => 'Notizen';

  @override
  String get noteYours => 'Deine Notiz';

  @override
  String get noteAdd => 'Notiz hinzufügen';

  @override
  String get noteEdit => 'Bearbeiten';

  @override
  String get noteSave => 'Speichern';

  @override
  String get noteDelete => 'Notiz löschen';

  @override
  String get noteHint => 'Was willst du dir von dieser Karte merken?';

  @override
  String get notesEmpty =>
      'Noch keine Notizen. Öffne eine gespeicherte Karte und schreib auf, was du dir merken willst.';

  @override
  String get pathUnlock => 'Alle Kurse freischalten';

  @override
  String get pathFreeLine => 'Die ersten zwei Karten jedes Kurses sind gratis.';

  @override
  String pathNextPart(int n) {
    return 'Level $n: tiefer gehen';
  }

  @override
  String pathDeeperLine(int n) {
    return '$n weitere Karten zum selben Thema, schwerer.';
  }

  @override
  String get pathAgain => 'Noch einmal lesen';

  @override
  String get subjectKicker => 'Fach';

  @override
  String subjectReadOf(int n, int total) {
    return '$n von $total Karten gelesen';
  }

  @override
  String subjectRight(int right, int answered) {
    return '$right richtig von $answered beantwortet';
  }

  @override
  String subjectToNext(int n, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n richtige Antworten bis Level $level',
      one: 'Eine richtige Antwort bis Level $level',
    );
    return '$_temp0';
  }

  @override
  String get subjectLevel => 'Level';

  @override
  String subjectInside(String subject) {
    return 'In $subject';
  }

  @override
  String get journeySubjectsTap => 'Tippe auf ein Fach für seine Seite.';

  @override
  String moveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Basisraten',
      'survivorship': 'Überlebende',
      'regression': 'Regression zur Mitte',
      'confirmation': 'Bestätigung',
      'anchoring': 'Anker',
      'sampling': 'Stichprobe',
      'confounding': 'Störfaktoren',
      'counterfactual': 'Verglichen womit',
      'multipleComparisons': 'Viele Versuche',
      'availability': 'Verfügbarkeit',
      'sunkCost': 'Versunkene Kosten',
      'conjunction': 'Konjunktion',
      'conditional': 'Bedingte Wahrscheinlichkeit',
      'independence': 'Unabhängigkeit',
      'coincidence': 'Zufälle',
      'exponential': 'Exponentielles Wachstum',
      'reflection': 'Die schnelle Antwort',
      'simpson': 'Gesamtzahlen',
      'estimation': 'Schätzen',
      'computation': 'Durchrechnen',
      'other': 'Denken',
    });
    return '$_temp0';
  }

  @override
  String moveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Wie genau ein Test ist, sagt nicht, wie wahrscheinlich es dich betrifft',
      'survivorship': 'Die Daten, die du hast, sind die, die überlebt haben',
      'regression': 'Extreme pendeln sich von selbst zurück',
      'confirmation': 'Nach einem Ja zu suchen ist kein Test',
      'anchoring': 'Die erste genannte Zahl verschiebt alle danach',
      'sampling':
          'Wer in der Stichprobe landet, entscheidet, was sie sagen kann',
      'confounding': 'Vielleicht verursacht etwas anderes beides',
      'counterfactual': 'Eine Veränderung sagt nichts ohne Vergleich',
      'multipleComparisons': 'Teste genug Dinge, und eines besteht',
      'availability': 'Leicht vorstellbar heißt nicht häufig',
      'sunkCost':
          'Ausgegeben ist ausgegeben; entscheiden lässt sich nur, was bleibt',
      'conjunction':
          'Details machen eine Geschichte glaubhafter und unwahrscheinlicher',
      'conditional': 'Was du erfährst, ändert die Chancen',
      'independence': 'Der Zufall hat kein Gedächtnis',
      'coincidence': 'Seltenes ist häufig, wenn es viele Versuche gibt',
      'exponential': 'Für Verdopplung hat niemand ein Gefühl',
      'reflection': 'Die Antwort, die zuerst kommt, ist die zu prüfende',
      'simpson': 'Ein Ganzes kann kippen, wohin kein Teil kippt',
      'estimation': 'Zerlege das Unbeantwortbare in Schätzbares',
      'computation': 'Eine Aufgabe, die du wirklich lösen kannst',
      'other': 'Denken',
    });
    return '$_temp0';
  }

  @override
  String get threeSend => 'Teilen';

  @override
  String get threeWhy => 'Das Warum';

  @override
  String threeYesterday(int score) {
    return 'Die drei von gestern: $score von 300.';
  }

  @override
  String get fiveTitle => 'Herausforderung des Tages';

  @override
  String get fiveSame => 'Heute dieselben fünf für alle. Etwa zwei Minuten.';

  @override
  String get fiveDone => 'Herausforderung des Tages · geschafft';

  @override
  String dailyOf(int max) {
    return 'von $max';
  }

  @override
  String dailyPickRight(String answer) {
    return 'Richtig: $answer';
  }

  @override
  String dailyPickWrong(String answer) {
    return 'Nicht ganz. Richtig: $answer';
  }

  @override
  String dailyYourPick(String answer) {
    return 'Deine Antwort: $answer';
  }

  @override
  String dailyBetter(int pct, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Besser als $pct % der $n Spieler von heute.',
    );
    return '$_temp0';
  }

  @override
  String dailyPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bisher $n Spieler heute.',
      one: 'Bisher 1 Spieler heute.',
    );
    return '$_temp0';
  }

  @override
  String dailyFirst(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Unter den ersten $n heute: noch zu wenige für einen Vergleich.',
      one: 'Als Erster heute dabei: noch zu wenige für einen Vergleich.',
    );
    return '$_temp0';
  }

  @override
  String get dailyCounting => 'Die Spieler von heute werden gezählt …';

  @override
  String dailyAverage(int right, int total, String avg) {
    return 'Du hattest $right von $total richtig. Bei diesen haben Leser im Schnitt $avg richtig.';
  }

  @override
  String get dailyUncounted =>
      'Die Spieler von heute lassen sich gerade nicht zählen.';

  @override
  String get dailyEach => 'Frage für Frage';

  @override
  String dailyItemRight(int pct) {
    return '$pct % der Spieler von heute lagen richtig';
  }

  @override
  String dailyItemGuess(String guess) {
    return 'Durchschnittliche Schätzung heute: $guess';
  }

  @override
  String get dailyItemFew => 'Noch zu wenige Antworten für einen Vergleich';

  @override
  String fiveYesterday(int score) {
    return 'Die fünf von gestern: $score von 500.';
  }

  @override
  String fiveShareHead(String date) {
    return 'Astute · Herausforderung des Tages · $date';
  }

  @override
  String fiveChallengeLine(int right) {
    return 'Bei den fünf von heute auf Astute hatte ich $right von 5 richtig. Schaffst du mehr?';
  }

  @override
  String get fiveChallengeAll =>
      'Bei den fünf von heute auf Astute hatte ich alle 5 richtig. Schaffst du das auch?';

  @override
  String get fiveChallengeInvite =>
      'Die Herausforderung des Tages auf Astute. Wie viele schaffst du?';

  @override
  String threeShareHeadIn(String subject, String date) {
    return 'Astute · Die drei von heute · $subject · $date';
  }

  @override
  String dailyShareScore(int score, int max, int day) {
    return '$score von $max · Tag $day';
  }

  @override
  String dailyShareScoreAlone(int score, int max) {
    return '$score von $max';
  }

  @override
  String get skillsTitle => 'Was lernen';

  @override
  String get skillsTitleMark => 'lernen';

  @override
  String get skillsLine =>
      'Jede Antwort bewegt deine Punktzahl. Karten, die trainieren, was du wählst, tragen sein Zeichen.';

  @override
  String get skillsDone => 'Fertig';

  @override
  String get skillsFocus => 'IM FOKUS';

  @override
  String get skillMarkKicker => 'DIESE KARTE TRAINIERT';

  @override
  String skillMarkLabel(String skill) {
    return 'Trainiert $skill';
  }

  @override
  String get skillMarkBody =>
      'Eine der Fähigkeiten, die du in den Fokus gestellt hast. Jede Antwort auf einer Karte wie dieser bewegt deine Punktzahl darin.';

  @override
  String get skillMarkOpen => 'Diese Fähigkeit ansehen';

  @override
  String get trainingTitle => 'Dein Training';

  @override
  String get trainingLine =>
      'Jede Antwort bewegt deine Punktzahl, eine schwere Karte richtig am meisten. Nach oben gibt es keine Grenze.';

  @override
  String get trainingOthers => 'Die anderen';

  @override
  String get trainingEmpty =>
      'Wähle, worin du besser werden willst. Jede Antwort auf einer Karte, die es trainiert, bewegt deine Punktzahl darin, und die Karte trägt sein Zeichen.';

  @override
  String get trainingPick => 'Fähigkeiten wählen';

  @override
  String trainingMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'und $n weitere',
      one: 'und 1 weitere',
    );
    return '$_temp0';
  }

  @override
  String get aimTitle => 'Wo willst du klarer sehen?';

  @override
  String get aimLine =>
      'Wähl eins. Jeden Tag gibt es Karten dafür, und du kannst es jederzeit ändern.';

  @override
  String aimWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Diese Woche $n Karten dafür',
      one: 'Diese Woche 1 Karte dafür',
      zero: 'Diese Woche keine Karte dafür',
    );
    return '$_temp0';
  }

  @override
  String answersRightOf(int right, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right von $n richtig',
      one: '1 von $n richtig',
    );
    return '$_temp0';
  }

  @override
  String get aimOpen => 'Alles für dieses Ziel';

  @override
  String get aimPlus =>
      'Mit Astute+: jeder Kurs dazu, und jede Woche eine Notiz, wo du danebenliegst.';

  @override
  String get aimNone =>
      'Wähl, wo du klarer sehen willst: Jeden Tag gibt es Karten dafür.';

  @override
  String get aimPick => 'Ziel wählen';

  @override
  String get strengthsTitle => 'Wo du stark bist';

  @override
  String get strengthsLine =>
      'Aus deinen Antworten gelesen, nicht gewählt: wo du am meisten richtig hast und wo du danebenliegst.';

  @override
  String strengthsFew(String skills) {
    return 'Noch zu wenige Antworten: $skills.';
  }

  @override
  String strengthsPractice(String skill) {
    return '$skill üben';
  }

  @override
  String get strengthsBest => 'Deine Stärke';

  @override
  String get strengthsWeak => 'Wo du am häufigsten danebenliegst';

  @override
  String get strengthsLocked =>
      'Wo du am häufigsten danebenliegst, und der Rest, mit Astute+.';

  @override
  String get strengthsEmpty =>
      'Noch ein paar Antworten, dann siehst du hier, wo du stark bist.';

  @override
  String get readTitle => 'Wo du schon klar siehst';

  @override
  String get readBlind => 'Dein blinder Fleck';

  @override
  String get readLocked =>
      'Fünf Karten zu deinem blinden Fleck und dein ganzes Profil, mit Astute+.';

  @override
  String get readEmpty =>
      'Noch ein paar Antworten, dann siehst du hier, wo du klar siehst und wo nicht.';

  @override
  String get readNoAim =>
      'Wähl oben, wo du klarer sehen willst: Deine Antworten zeigen dir, wo du es schon tust.';

  @override
  String get readLine =>
      'Die Fähigkeiten, die dieses Ziel braucht, aus deinen Antworten gelesen: wo du klar siehst, und dein blinder Fleck.';

  @override
  String get readOthers => 'Der Rest deines Profils';

  @override
  String get focusTitle => 'Der Fokus der Woche';

  @override
  String get focusFromGoal =>
      'Aus deinem Ziel gewählt: jede Woche eine andere Fähigkeit.';

  @override
  String get focusFromMisses =>
      'Aus deinen Antworten gewählt: wo du am häufigsten danebenliegst.';

  @override
  String get focusLine =>
      'Karten, die ihn trainieren, tragen sein Zeichen. Am Sonntag: wie die Woche lief.';

  @override
  String focusLast(String skill) {
    return 'Letzte Woche: $skill';
  }

  @override
  String focusNext(String skill) {
    return 'Ab Montag: $skill';
  }

  @override
  String get focusResult => 'Wie die Woche lief';

  @override
  String get focusPlus =>
      'Mit Astute+ wählen deine Antworten den Fokus: wo du am häufigsten danebenliegst.';

  @override
  String get focusMarkBody =>
      'Diese Woche trainierst du diese Fähigkeit: Karten, die sie trainieren, tragen dieses Zeichen. Am Sonntag siehst du, wie es lief.';

  @override
  String focusShelf(String skill) {
    return 'Fokus der Woche: $skill';
  }

  @override
  String get focusShelfLine => 'Karten dafür, noch nicht gelesen.';

  @override
  String get focusOpen => 'Deine Woche';

  @override
  String get scoreTitle => 'Astute-Punktzahl';

  @override
  String scoreWeek(String n) {
    return '$n diese Woche';
  }

  @override
  String get scoreStart => 'Deine erste Antwort startet sie.';

  @override
  String scoreMoveLabel(String name, String n) {
    return '$name: $n für diese Antwort';
  }

  @override
  String scoreAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'aus $n Antworten',
      one: 'aus 1 Antwort',
    );
    return '$_temp0';
  }

  @override
  String get videoKicker => 'Video';

  @override
  String get videoPlay => 'Abspielen';

  @override
  String get videoPause => 'Pause';

  @override
  String get videoWatchAgain => 'Noch einmal ansehen';

  @override
  String get videoOffline =>
      'Das Video braucht eine Verbindung. Tippe, um es noch einmal zu versuchen.';

  @override
  String get skillsRowTitle => 'Was du lernen willst';

  @override
  String skillName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Kritisches Denken',
      'decisions': 'Besser entscheiden',
      'money': 'Geld und Sparen',
      'numbers': 'Zahlen und Statistik',
      'talk': 'Kommunizieren',
      'persuade': 'Überzeugen',
      'people': 'Menschen verstehen',
      'fakes': 'Fakes erkennen',
      'science': 'Wissenschaftlich denken',
      'focus': 'Konzentration',
      'lead': 'Führung',
      'culture': 'Allgemeinwissen',
      'other': '$key',
    });
    return '$_temp0';
  }

  @override
  String skillLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Ein gutes Argument von einem täuschenden unterscheiden.',
      'decisions': 'Mit Risiken und Wahrscheinlichkeiten entscheiden, nicht aus dem Bauch.',
      'money': 'Preise, Zinsen, Angebote: wohin dein Geld geht.',
      'numbers': 'Prozente und Diagramme lesen, ohne sich täuschen zu lassen.',
      'talk': 'Verstanden werden, mündlich und schriftlich.',
      'persuade': 'Überzeugen und merken, wenn man dich überzeugen will.',
      'people': 'Warum Menschen tun, was sie tun.',
      'fakes': 'Falschmeldungen, gefälschte Fotos und aufgeblasene Studien erkennen.',
      'science': 'Eine Idee prüfen, bevor man ihr glaubt.',
      'focus': 'Die Aufmerksamkeit länger dort halten, wo sie zählt.',
      'lead': 'Eine Gruppe führen und für alle entscheiden.',
      'culture': 'Geschichte, Wissenschaft, Kunst: was alle zitieren.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get perkFiveShort =>
      'Auf deinem Niveau, und was du verfehlst, kommt wieder.';

  @override
  String get perkShelvesTitle => 'Bücher in 15 Minuten, und jeder Kurs';

  @override
  String get perkShelvesLine => 'Alle offen. Die Bücher auch zum Anhören.';

  @override
  String get perkGapShort =>
      'Wie sicher du bist gegen wie oft du richtigliegst.';

  @override
  String get perkReadShort => 'Zum Wiederöffnen, wann du willst.';

  @override
  String get trialToday => 'Heute · alles von Astute+, gratis';

  @override
  String trialReminder(int day) {
    return 'Tag $day · wir erinnern dich';
  }

  @override
  String trialCharge(int day, String price, String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'year': 'im Jahr',
      'other': 'im Monat',
    });
    return 'Tag $day · $price $_temp0, automatisch verlängert, bis du kündigst';
  }

  @override
  String chargedTodayRenews(String price, String suffix) {
    return '$price$suffix, heute abgebucht und automatisch verlängert, bis du kündigst';
  }

  @override
  String renewsAfterFree(int days, String price, String suffix) {
    return '$days Tage gratis, dann $price$suffix, automatisch verlängert, bis du kündigst';
  }

  @override
  String cancelHow(String where) {
    return 'Kündige jederzeit unter $where, spätestens 24 Stunden vor der Verlängerung.';
  }

  @override
  String get cancelWhereIos => 'Einstellungen › dein Name › Abonnements';

  @override
  String get cancelWhereAndroid => 'Google Play › Zahlungen & Abos › Abos';

  @override
  String storeAsking(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Preise werden beim App Store abgefragt …',
      'other': 'Preise werden bei Google Play abgefragt …',
    });
    return '$_temp0';
  }

  @override
  String storeUnreachable(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Der App Store ist nicht erreichbar',
      'other': 'Google Play ist nicht erreichbar',
    });
    return '$_temp0';
  }

  @override
  String get storeUnreachableLine =>
      'Preise und Testphase kommen vom Store. Prüfe deine Verbindung und versuch es noch einmal.';

  @override
  String get tryAgain => 'Noch einmal versuchen';

  @override
  String get purchasePending =>
      'Warte auf Freigabe. Astute+ öffnet sich, sobald die Zahlung durch ist.';

  @override
  String get oneMoment => 'Einen Moment …';

  @override
  String get purchaseConfirming => 'Zahlung wird bestätigt …';

  @override
  String get purchaseConfirmingSlow =>
      'Das dauert länger als sonst. Die Zahlung ist sicher: Astute+ wird von selbst freigeschaltet.';

  @override
  String get closeLabel => 'Schließen';

  @override
  String get thatDidNotGoThrough => 'Das hat nicht geklappt.';

  @override
  String get plusIsBack => 'Astute+ ist zurück.';

  @override
  String get nothingToRestore => 'Nichts zum Wiederherstellen in diesem Konto.';

  @override
  String get planYearly => 'Jährlich';

  @override
  String get planMonthly => 'Monatlich';

  @override
  String get perYearShort => '/Jahr';

  @override
  String get perMonthShort => '/Monat';

  @override
  String get perYear => 'pro Jahr';

  @override
  String aMonth(String price) {
    return '$price im Monat';
  }

  @override
  String savePercent(int n) {
    return 'SPARE $n %';
  }

  @override
  String get perMonth => 'pro Monat';

  @override
  String get billedMonthly => 'monatliche Abrechnung';

  @override
  String get cancelTheTrial => 'Test abbrechen';

  @override
  String get cancelAnyTime => 'Jederzeit kündbar';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get termsOfUse => 'Nutzungsbedingungen';

  @override
  String get privacyPolicy => 'Datenschutz';

  @override
  String planPrice(String label, String price, String per) {
    return '$label, $price $per';
  }

  @override
  String get pickASideNoRightAnswer =>
      'Wähl eine Seite. Es gibt keine richtige Antwort.';

  @override
  String get estimateCloseEnough => 'Schätze. Nah dran zählt.';

  @override
  String get tapToReveal => 'Tippen zum Aufdecken';

  @override
  String get verdictRight => 'Richtig.';

  @override
  String get verdictClose => 'Nah genug.';

  @override
  String get verdictWrong => 'Nicht ganz.';

  @override
  String verdictSure(int pct) {
    return 'Du warst dir zu $pct % sicher.';
  }

  @override
  String verdictYouSaid(String given) {
    return 'Du sagtest $given';
  }

  @override
  String verdictYouSaidSure(String given, int pct) {
    return 'Du sagtest $given, zu $pct % sicher';
  }

  @override
  String verdictRightIs(String answer) {
    return 'Richtig: $answer';
  }

  @override
  String verdictRightWithin(String answer, String low, String high) {
    return 'Richtig: $answer ($low bis $high zählte)';
  }

  @override
  String get giveMeANudge => 'Gib mir einen Schubs';

  @override
  String get beingRightMattersLess =>
      'Recht zu haben zählt weniger als zu wissen, wie oft du es hast.';

  @override
  String get writeItBeforeTheirs => 'Schreib es auf, bevor du ihres liest.';

  @override
  String get youAnsweredThisOne => 'Die hast du schon beantwortet.';

  @override
  String get reviewGotIt => 'Richtig';

  @override
  String get reviewNotThisTime => 'Diesmal nicht';

  @override
  String get reviewSkipped => 'Die hast du übersprungen';

  @override
  String get reviewYourSide => 'Deine Seite';

  @override
  String get reviewYourAnswer => 'Deine Antwort';

  @override
  String get reviewTapForWhy => 'Tippe auf eine Antwort, um zu sehen, warum.';

  @override
  String reviewYouSaid(String answer) {
    return 'Deine Antwort: $answer';
  }

  @override
  String difficultyLabel(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'easy': 'Leicht',
      'medium': 'Mittel',
      'hard': 'Schwer',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String commitBeforeYouTurn(String difficulty) {
    return '$difficulty · leg dich fest, bevor du sie umdrehst.';
  }

  @override
  String get yourAnswer => 'Deine Antwort';

  @override
  String get checkMyAnswer => 'Meine Antwort prüfen';

  @override
  String get howSureAreYou => 'Wie sicher bist du?';

  @override
  String percentSure(int n) {
    return '$n Prozent sicher';
  }

  @override
  String get inOneLineWhy => 'In einer Zeile — warum?';

  @override
  String get because => 'Weil…';

  @override
  String get nowShowMeTheOtherSide => 'Jetzt zeig mir die andere Seite';

  @override
  String get skipShowMeAnyway => 'Überspringen — trotzdem zeigen';

  @override
  String get youTookCaps => 'DU HAST GEWÄHLT';

  @override
  String get putSimplyCaps => 'EINFACH GESAGT';

  @override
  String get explainLikeImThree => 'Erklär es mir wie einem Kind';

  @override
  String get whatTheOtherSideSaysCaps => 'WAS DIE ANDERE SEITE SAGT';

  @override
  String get whatTheOtherSideSays => 'Was die andere Seite sagt';

  @override
  String theTrap(String trap) {
    return 'Die Falle: $trap';
  }

  @override
  String youTookTheSide(String side) {
    return 'Du hast die Seite gewählt: $side';
  }

  @override
  String atPercentSure(int n) {
    return ' mit $n % Sicherheit';
  }

  @override
  String youGotThisOne(String sure) {
    return 'Die hattest du richtig$sure';
  }

  @override
  String youSaidAnswer(String answer, String sure) {
    return 'Du sagtest $answer$sure';
  }

  @override
  String get swipeForTheNextOne => 'Wischen für die nächste';

  @override
  String get musicSound => 'Ton in Musikkarten';

  @override
  String get musicSoundIsOff => 'Der Ton der Musikkarten ist aus.';

  @override
  String get musicSoundTurnOn => 'Einschalten';

  @override
  String get thatWasTheOnlyOne => 'Das war die einzige';

  @override
  String get lastOne => 'Die letzte';

  @override
  String deckEndTitle(String word) {
    return 'Das waren alle $word.';
  }

  @override
  String get deckEndAgain => 'Noch einmal von vorn';

  @override
  String indexOfN(int i, int n) {
    return '$i/$n';
  }

  @override
  String get couldNotRenderCard => 'Die Karte konnte nicht gezeichnet werden.';

  @override
  String get textCopiedInstead => 'Stattdessen wurde der Text kopiert.';

  @override
  String get copiedToClipboard => 'In die Zwischenablage kopiert.';

  @override
  String get rendering => 'Wird gezeichnet…';

  @override
  String get theSourceGoesWithIt => 'Die Quelle geht mit';

  @override
  String get shareMyDay => 'Teilen';

  @override
  String climbedTo(String rung) {
    return 'Heute hat dich auf $rung gebracht';
  }

  @override
  String rightOfAsked(int right, int asked) {
    return '$right von $asked richtig';
  }

  @override
  String saidSure(int sure) {
    return '$sure % sicher';
  }

  @override
  String cardsCameBack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n Karten, die du vor Tagen beantwortet hast, sind wieder da: Sitzen die Antworten noch?',
      one: 'Eine Karte, die du vor Tagen beantwortet hast, ist wieder da: Sitzt die Antwort noch?',
    );
    return '$_temp0';
  }

  @override
  String get cameBack => 'Weißt du es noch?';

  @override
  String get holdACardYouLike => 'Gefällt sie? Halten';

  @override
  String likedToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n heute gemocht',
      one: '1 heute gemocht',
    );
    return '$_temp0';
  }

  @override
  String get liked => 'Gemocht';

  @override
  String likedN(int n) {
    return 'Gemocht · $n';
  }

  @override
  String get nothingLikedYet => 'Noch nichts gemocht';

  @override
  String get likeThisPill => 'Diese Karte mögen';

  @override
  String get removeFromLiked => 'Aus Gemocht entfernen';

  @override
  String get removedFromLiked => 'Aus Gemocht entfernt.';

  @override
  String get lessLikeThis => 'Weniger davon';

  @override
  String get whatYouLikedLandsHere => 'Die, die du nochmal lesen würdest';

  @override
  String get holdToLikeLandsHere =>
      'Halte eine Karte, die dir gefällt, und sie landet hier — und die App gibt dir mehr davon.';

  @override
  String get tapTheBookmarkLandsHere =>
      'Tippe auf das Lesezeichen einer Karte und sie landet hier — die, die dein Denken verändert haben, behalten.';

  @override
  String get nudgeTitle => 'Deine fünf sind bereit';

  @override
  String get nudgeEveningTitle => 'Noch Zeit für deine fünf';

  @override
  String get nudgeBookTitle => 'Diese Woche gratis';

  @override
  String nudgeBookBody(String title, String author, int minutes) {
    return '$title von $author: die großen Ideen in $minutes Minuten.';
  }

  @override
  String get nudgeFreezeTitle => 'Deine Serie ist geschützt';

  @override
  String nudgeFreezeBody(String question) {
    return 'Gestern hat dein Joker übernommen. Heute: $question';
  }

  @override
  String get nudgeSureTitle => 'Bei dieser warst du sicher';

  @override
  String nudgeSureBody(String question, int sure) {
    return '$question — du hast $sure % gesagt.';
  }

  @override
  String nudgeTwoWeeksTitle(int read) {
    return 'Vor zwei Wochen hattest du $read Karten gelesen';
  }

  @override
  String nudgeTwoWeeksBody(int gap, String question) {
    return 'Deine Sicherheit lag $gap Punkte daneben. Heute: $question';
  }

  @override
  String nudgeTwoWeeksBodyNoGap(int answered, String question) {
    return 'Bisher $answered beantwortet. Heute: $question';
  }

  @override
  String get yourJourney => 'Deine Reise';

  @override
  String journeySince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Seit deinem letzten Besuch vor $days Tagen',
      one: 'Seit deinem letzten Besuch gestern',
      zero: 'Seit deinem letzten Besuch heute',
    );
    return '$_temp0';
  }

  @override
  String journeySinceMark(String n) {
    return '$n seit deinem letzten Besuch';
  }

  @override
  String get thePath => 'Der Weg';

  @override
  String get youAreHere => 'DU BIST HIER';

  @override
  String reachedOn(String date) {
    return 'Erreicht am $date';
  }

  @override
  String readSoFar(int n, int of) {
    return '$n von $of bisher gelesen';
  }

  @override
  String nRead(int n) {
    return '$n gelesen';
  }

  @override
  String get topLevel => 'Höchstes Level';

  @override
  String plusNToday(int n) {
    return '+$n heute';
  }

  @override
  String get bySubject => 'Nach Fach';

  @override
  String get pts => 'Punkte';

  @override
  String nStillWithYou(int n) {
    return '$n noch da';
  }

  @override
  String nMoves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Muster',
      one: '1 Muster',
    );
    return '$_temp0';
  }

  @override
  String get scoreStartsToday =>
      'Dein Punktestand beginnt mit den fünf von heute.';

  @override
  String get anonymousUsage => 'Nutzungsdaten';

  @override
  String get anonymousUsageLine =>
      'Wie die App genutzt wird – was gelesen, behalten und gesagt wird und was schiefgeht –, damit die nächsten Karten besser sind. Nie dein Name, deine E-Mail oder was du schreibst.';

  @override
  String get usageOn => 'Geteilt, ohne deinen Namen und deine Worte.';

  @override
  String get usageOff => 'Es wird nichts mehr gemessen.';

  @override
  String get consentTitle => 'Hilfst du, Astute besser zu machen?';

  @override
  String get consentLine =>
      'Teile, wie du die App nutzt – nie deinen Namen, deine E-Mail oder was du schreibst.';

  @override
  String get consentCardLine =>
      'Wir zählen, wie die App genutzt wird – ohne Werbung und nie mit deinem Namen.';

  @override
  String get consentNo => 'Nein, danke';

  @override
  String get consentYes => 'Ja, teilen';

  @override
  String consentChangeLater(String profile, String setting) {
    return 'Du kannst das jederzeit unter $profile › $setting ändern.';
  }

  @override
  String get genresTitle => 'Welche Teile?';

  @override
  String get genresLine =>
      'Tippe ein Genre an, um es zu überspringen. Halte es, und die kleineren Themen darin öffnen sich direkt darunter.';

  @override
  String get partsOfferLine =>
      'Nach ein paar Tagen kennst du die Karten. Behalte in jedem Fach die Teile, die du willst, und lass den Rest.';

  @override
  String get partsOfferRow => 'Wähle die Teile jedes Fachs, die du magst';

  @override
  String get partsOfferChoose => 'Teile wählen';

  @override
  String get partsOfferNotNow => 'Nicht jetzt';

  @override
  String get insideGenre => 'Darin';

  @override
  String nOfSixOn(int n, int total) {
    return '$n von $total an';
  }

  @override
  String get offInYourMix => 'nicht in deinem Mix';

  @override
  String continueGenresOn(int on, int total) {
    return 'Weiter · $on von $total Genres an';
  }

  @override
  String get mixRarely => 'Selten';

  @override
  String get mixSometimes => 'Manchmal';

  @override
  String get mixOften => 'Oft';

  @override
  String get mixALot => 'Viel';

  @override
  String get mixFull => 'Voll';

  @override
  String get forYouChip => 'FÜR DICH';

  @override
  String get againChip => 'NOCHMAL';

  @override
  String get magicLine =>
      'Fünf Karten am Tag, für dich gewählt: aus deinem Mix, auf deinem Niveau, und was du falsch hast, kommt wieder. Ab morgen.';

  @override
  String get plusCardHeadline => 'Alle fünf, deine.';

  @override
  String get plusCardLine =>
      'Fünf Karten am Tag aus deinem Mix, auf deinem Niveau. Deine Reise. Dein ganzes Archiv.';

  @override
  String get archiveBeforeThisWeek => 'Vor dieser Woche';

  @override
  String get weekKeptThreeOwn =>
      'Sieben Tage am Stück: morgen sind drei der fünf deine.';

  @override
  String get weekKeptSundayFourOwn =>
      'Sieben Tage am Stück, und morgen ist Sonntag: vier der fünf sind deine.';

  @override
  String get topOfTheWeek => 'Top der Woche';

  @override
  String get topOfTheMonth => 'Top des Monats';

  @override
  String topIn(String subject) {
    return 'Top in $subject';
  }

  @override
  String get topLineWeek =>
      'Am meisten gemocht, behalten und erzählt in den letzten 7 Tagen';

  @override
  String get topLineMonth =>
      'Am meisten gemocht, behalten und erzählt in den letzten 30 Tagen';

  @override
  String get topWeek => 'Woche';

  @override
  String get topMonth => 'Monat';

  @override
  String topReaders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Leser',
      one: '1 Leser',
    );
    return '$_temp0';
  }

  @override
  String get topPicksTitle => 'Astutes Auswahl';

  @override
  String get topPicksLine => 'Gute Karten für den Anfang.';

  @override
  String get readMark => 'Gelesen';

  @override
  String get lovedSinceTheStart => 'Seit Beginn am meisten geliebt';

  @override
  String lovedIn(String subject) {
    return 'Am meisten geliebt in $subject';
  }

  @override
  String get lovedLine =>
      'Was Leser am häufigsten behalten haben und du noch nicht gelesen hast';

  @override
  String get forYouShelf => 'Für dich';

  @override
  String get forYouLine => 'Was dein Lesen nach vorn stellt';

  @override
  String get cardComing => 'Wird geladen';

  @override
  String get cardNoSignal => 'Keine Verbindung';

  @override
  String get cardNoSignalLine => 'Sie erscheint, sobald du wieder online bist.';

  @override
  String get exploreOffline =>
      'Du bist offline. Das ist Entdecken, wie es zuletzt gelesen wurde.';

  @override
  String get askYourselfCaps => 'FRAG DICH';

  @override
  String get themeMyths => 'Mythen entlarvt';

  @override
  String get themeMythsLine => 'Was fast alle glauben, und warum es falsch ist';

  @override
  String get themeParadoxes => 'Paradoxe';

  @override
  String get themeParadoxesLine =>
      'Zwei wahre Dinge, die nicht beide wahr sein dürften';

  @override
  String get themeNumbers => 'Zahlen, die überraschen';

  @override
  String get themeNumbersLine => 'Wo die Zahl die Wendung ist';

  @override
  String get themePractical => 'Heute anwenden';

  @override
  String get themePracticalLine =>
      'Etwas zum Ausprobieren oder zum Weitererzählen, noch vor heute Abend';

  @override
  String get themeOrigins => 'Woher es kommt';

  @override
  String get themeOriginsLine => 'Die Anfänge von Dingen, die du täglich nutzt';

  @override
  String get themeStories => 'Wahre Geschichten';

  @override
  String get themeStoriesLine => 'Dinge, die wirklich passiert sind';

  @override
  String get storyHint => 'Tipp für weiter · halt gedrückt für Pause';

  @override
  String get storyTapOn => 'Tipp für weiter';

  @override
  String get storyPrevious => 'Zurück';

  @override
  String get storyClose => 'Geschichte schließen';

  @override
  String get storySave => 'Behalten';

  @override
  String get storySaved => 'Behalten';

  @override
  String get storyShare => 'Teilen';

  @override
  String get storyOpenCard => 'Karte öffnen';

  @override
  String get themeDebates => 'Wähle eine Seite';

  @override
  String get themeDebatesLine =>
      'Keine richtige Antwort, nur ein besseres Argument';

  @override
  String get themeWorkItOut => 'Rechne es aus';

  @override
  String get themeWorkItOutLine =>
      'Schätz die Zahl, bevor die Karte sie dir verrät';

  @override
  String get themeSeen => 'Zum Ansehen';

  @override
  String get themeSeenLine => 'Karten, die ihren Punkt zeichnen';

  @override
  String get themeSharpest => 'Für die Schärfsten';

  @override
  String get themeSharpestLine => 'Die schwierigsten Karten, die es gibt';

  @override
  String get themePast0 => 'Die Antike';

  @override
  String get themePast1 => '17. bis 19. Jahrhundert';

  @override
  String get themePast2 => 'Das letzte Jahrhundert';

  @override
  String get themePastLine => 'Jedes Mal eine andere Epoche';

  @override
  String get themePlace0 => 'Asien und Naher Osten';

  @override
  String get themePlace1 => 'Amerika';

  @override
  String get themePlace2 => 'Europa';

  @override
  String get themePlaceLine => 'Jedes Mal ein anderer Teil der Welt';

  @override
  String get themeTrueOrFalse => 'Wahr oder falsch?';

  @override
  String get themeTrueOrFalseLine =>
      'Entscheide vor dem Umdrehen. Die meisten liegen falsch';

  @override
  String get themeReasoning => 'Nur Denken';

  @override
  String get themeReasoningLine =>
      'Nichts zum Auswendiglernen: nur ein Weg, es zu durchdenken';

  @override
  String get themeIdeas => 'Große Ideen';

  @override
  String get themeIdeasLine =>
      'Die Theorie hinter den Dingen, eine Idee nach der anderen';

  @override
  String get themeCurious => 'Einfach neugierig';

  @override
  String get themeCuriousLine => 'Aus Freude am Warum';

  @override
  String get themeMoving => 'In Bewegung';

  @override
  String get themeMovingLine => 'Was sich gerade ändert, und warum es zählt';

  @override
  String get themeHowItWorks => 'Wie es wirklich funktioniert';

  @override
  String get themeHowItWorksLine =>
      'Der Mechanismus hinter etwas, das du jeden Tag siehst';

  @override
  String get themePuzzles => 'Knobeln';

  @override
  String get themePuzzlesLine => 'Rätsel für einen Stift und eine Minute';

  @override
  String weekRecapMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weitere aus deiner Woche mit Astute+',
      one: '1 weitere aus deiner Woche mit Astute+',
    );
    return '$_temp0';
  }

  @override
  String get weekReviewTitle => 'Die Woche wiederholen';

  @override
  String get weekReviewLine =>
      'Die Fragen deiner Karten aus dieser Woche. Beantworte sie noch einmal: So bleiben sie.';

  @override
  String get weekReviewGo => 'Wiederholen';

  @override
  String get weekReviewNone =>
      'Die Karten, die du diese Woche liest, kommen hier zum Wiederholen zurück.';

  @override
  String get plusInTheApp =>
      'Astute+ gibt es in der App: Lade Astute auf iPhone oder Android und starte deine kostenlose Testphase.';

  @override
  String get purchaseComplete => 'Kauf abgeschlossen.';

  @override
  String get trialStartedTitle => 'Testphase gestartet.';

  @override
  String get successWelcome =>
      'Willkommen bei Astute+. Die fünf Karten von heute sind bereit.';

  @override
  String successWelcomeNamed(String name) {
    return 'Willkommen bei Astute+, $name. Die fünf Karten von heute sind bereit.';
  }

  @override
  String get successWelcomeTomorrow =>
      'Willkommen bei Astute+. Die fünf von morgen sind ganz deine.';

  @override
  String successWelcomeTomorrowNamed(String name) {
    return 'Willkommen bei Astute+, $name. Die fünf von morgen sind ganz deine.';
  }

  @override
  String get successFiveCards => '5 Karten am Tag';

  @override
  String get successArchive => 'Ganzes Archiv';

  @override
  String successPlanName(String plan) {
    return 'Astute+ $plan';
  }

  @override
  String successFreeUntil(String date, String price, String suffix) {
    return 'Gratis bis $date, dann $price$suffix';
  }

  @override
  String successRenewsLine(String date, String price, String suffix) {
    return 'Verlängert sich am $date · $price$suffix';
  }

  @override
  String get successReceipt => 'Beleg';

  @override
  String get letsStart => 'Los geht’s';

  @override
  String successFootFirstCharge(String date) {
    return 'Erste Abbuchung am $date · jederzeit kündbar';
  }

  @override
  String successFootRenews(String date) {
    return 'Verlängert sich am $date · jederzeit kündbar';
  }

  @override
  String get tryToday => 'HEUTE AUSPROBIEREN';

  @override
  String minutesShort(int n) {
    return '$n MIN';
  }

  @override
  String get sideOr => 'oder';

  @override
  String get nextStep => 'Nächster Schritt';

  @override
  String get showAllSteps => 'Alle zeigen';

  @override
  String get revealSeePicture => 'Bild ansehen';

  @override
  String get revealPlayScene => 'Selbst ausprobieren';

  @override
  String get revealBackToAnswer => 'Zurück zur Antwort';

  @override
  String get revealShowWorking => 'Rechenweg zeigen';

  @override
  String get sceneLockIn => 'Bestätigen';

  @override
  String get placeItDrag => 'Zieh am Lineal entlang.';

  @override
  String get placeItHappy => 'Passt das so?';

  @override
  String get placeItEstimate => 'Deine Schätzung';

  @override
  String get placeItNotSet => 'noch nicht gesetzt';

  @override
  String get placeItLock => 'Meine Schätzung bestätigen';

  @override
  String get sceneYou => 'DU';

  @override
  String get sceneTruth => 'WAHRHEIT';

  @override
  String get sceneTryAgain => 'Nochmal';

  @override
  String get sceneDrawHint => 'Zeichne deine Vermutung mit dem Finger';

  @override
  String get sceneHoldHint => 'Gedrückt halten';

  @override
  String get sceneSwipeHint => 'Wischen oder tippen';

  @override
  String get sceneCluesHint =>
      'Jetzt wählen oder den nächsten Hinweis aufdecken';

  @override
  String get sceneNextClue => 'Nächster Hinweis';

  @override
  String get sceneTranslateHint => 'Tippe auf eine markierte Stelle';

  @override
  String get sceneTrickHint => 'Tippe auf den Teil, der täuscht';

  @override
  String get sceneWhyHint => 'Weiter tippen, bis zur Wurzel';

  @override
  String get sceneTapToPick => 'Tippe deine Wahl';

  @override
  String get sceneShowMe => 'Zeig es mir';

  @override
  String get sceneYourGuess => 'Deine Vermutung';

  @override
  String sceneNOfM(int n, int m) {
    return '$n von $m';
  }

  @override
  String get reportProblem => 'Problem melden';

  @override
  String get reportedThanks => 'Gemeldet. Danke.';

  @override
  String get reportTitle => 'Was stimmt mit dieser Karte nicht?';

  @override
  String get reportLead =>
      'Wir prüfen jede Meldung anhand der Quellen und korrigieren die Karte.';

  @override
  String get reportFact => 'Ein Fakt ist falsch';

  @override
  String get reportAnswer => 'Die als richtig markierte Antwort ist falsch';

  @override
  String get reportSource => 'Die Quelle belegt es nicht';

  @override
  String get reportUnclear => 'Es ist unverständlich';

  @override
  String get reportTypo => 'Ein Tippfehler oder eine kaputte Zeile';

  @override
  String get reportOther => 'Etwas anderes';

  @override
  String get reportNoteHint => 'Alles, was uns beim Prüfen hilft (optional)';

  @override
  String get reportSend => 'Senden';

  @override
  String get reportSentToast => 'Danke. Wir prüfen es.';

  @override
  String get journeyPointsOff => 'Punkte daneben';

  @override
  String journeyOffNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Antworten mit Sicherheit, dann wird es gemessen.',
      one: 'Noch eine Antwort mit Sicherheit, dann wird es gemessen.',
    );
    return '$_temp0';
  }

  @override
  String get journeyYourScore => 'Dein Punktestand';

  @override
  String journeyPointsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Punkte',
      one: 'Punkt',
    );
    return '$_temp0';
  }

  @override
  String journeyGainedIn(String n) {
    return '+$n in 4 Wochen';
  }

  @override
  String journeyWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Diese Woche hast du bisher $n Punkte gesammelt.',
      one: 'Diese Woche hast du bisher 1 Punkt gesammelt.',
    );
    return '$_temp0';
  }

  @override
  String journeyWeekOf(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In der Woche vom $date hast du $n Punkte gesammelt.',
      one: 'In der Woche vom $date hast du 1 Punkt gesammelt.',
    );
    return '$_temp0';
  }

  @override
  String journeyCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten',
      one: '1 Karte',
    );
    return '$_temp0';
  }

  @override
  String journeyScoreCaption(String date) {
    return 'Dein Punktestand am Ende jeder Woche seit dem $date. Tippe auf einen Punkt, um diese Woche zu sehen.';
  }

  @override
  String journeyLevelOf(int n, int of) {
    return 'Level $n von $of';
  }

  @override
  String journeyStepFrom(String what, String rung) {
    return '$what\nbis $rung';
  }

  @override
  String journeyToGoCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten',
      one: '1 Karte',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Antworten',
      one: '1 Antwort',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Antworten mit Sicherheit',
      one: '1 Antwort mit Sicherheit',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten behalten',
      one: '1 Karte behalten',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte',
      one: '1 Punkt',
    );
    return '$_temp0';
  }

  @override
  String get journeyWorth => 'Gegenwert';

  @override
  String journeyBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Sachbücher',
      one: '1 Sachbuch',
    );
    return '$_temp0';
  }

  @override
  String journeyOrDocumentaries(int h) {
    return 'oder $h Std Dokus';
  }

  @override
  String journeyToFirstBook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'noch $n bis zum ersten Sachbuch',
      one: 'noch 1 bis zum ersten Sachbuch',
    );
    return '$_temp0';
  }

  @override
  String get journeyInARow => 'Am Stück';

  @override
  String journeyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String journeyBestActive(int best, int active, int days) {
    return 'Rekord $best · $active von $days';
  }

  @override
  String journeySubjectsOf(int n, int of) {
    return '$n von $of';
  }

  @override
  String journeySubjectsDashed(String month) {
    return 'Fächern · gestrichelt: $month';
  }

  @override
  String get journeySubjects => 'Fächern';

  @override
  String get journeyHowHard => 'Wie schwer';

  @override
  String get journeyOfThree => 'von 3';

  @override
  String get journeyHardNow => 'Die Karten, die du öffnest.';

  @override
  String journeyHardThen(String v, String month) {
    return 'Die Karten, die du öffnest. $v im $month';
  }

  @override
  String get journeyReadingTime => 'Lesezeit';

  @override
  String journeyHoursMinutes(int h, String m) {
    return '$h Std $m';
  }

  @override
  String journeyMinutes(int m) {
    return '$m Min';
  }

  @override
  String journeyMinAWeek(int now, int was) {
    return '$now Min pro Woche, anfangs $was Min';
  }

  @override
  String journeyMinThisWeek(int m) {
    return '$m Min diese Woche';
  }

  @override
  String journeyPointsOffFrom(int was) {
    return 'Punkte daneben, anfangs $was';
  }

  @override
  String journeyRungOrLess(String rung, int n) {
    return '$rung · max. $n';
  }

  @override
  String get journeyRightWhenSure => 'Richtig, wenn sicher';

  @override
  String journeyFromIn(String v, String month) {
    return 'Im $month waren es $v';
  }

  @override
  String get journeyMovesTitle => 'Erkannte Muster';

  @override
  String get journeySureEmpty =>
      'Erscheint, sobald du mit 80 % oder mehr antwortest.';

  @override
  String get journeyMovesEmpty =>
      'Erscheint, sobald du ein Muster auf zwei Karten erkennst.';

  @override
  String get journeyMissedEmpty =>
      'Sechs Antworten in einem zweiten Fach, dann wird es gemessen.';

  @override
  String get journeyFillsAsYouRead => 'Füllt sich, während du liest.';

  @override
  String journeyOfN(int n) {
    return 'von $n';
  }

  @override
  String journeyNewest(String name) {
    return 'Neuestes: $name';
  }

  @override
  String journeyStillWithYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Karten noch da',
      one: 'Karte noch da',
    );
    return '$_temp0';
  }

  @override
  String journeyRecallDays(int right, int of, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: 'einem Tag',
    );
    return '$right von $of nach $_temp0';
  }

  @override
  String journeyRecallWeeks(int right, int of, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks Wochen',
      one: 'einer Woche',
    );
    return '$right von $of nach $_temp0';
  }

  @override
  String journeyActiveDays(int active, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      one: '1 Tag',
    );
    return '$active von $_temp0';
  }

  @override
  String get journeyMostlyMorning => 'Meist morgens';

  @override
  String get journeyMostlyAfternoon => 'Meist nachmittags';

  @override
  String get journeyMostlyEvening => 'Meist abends';

  @override
  String get journeyMostlyNight => 'Meist nachts';

  @override
  String get journeyInTime => 'Durch die Zeit';

  @override
  String journeyYears(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString Jahre';
  }

  @override
  String journeyFromEra(String era) {
    return 'seit $era';
  }

  @override
  String get journeyEraAncient => 'der Antike';

  @override
  String get journeyEraMedieval => 'dem Mittelalter';

  @override
  String get journeyEraEarlyModern => 'dem 16. Jahrhundert';

  @override
  String get journeyEraNineteenth => 'dem 19. Jahrhundert';

  @override
  String get journeyEraTwentieth => 'dem 20. Jahrhundert';

  @override
  String get journeyEraRecent => '2000';

  @override
  String get journeyInPlace => 'Rund um die Welt';

  @override
  String journeyRegions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Regionen',
      one: '1 Region',
    );
    return '$_temp0';
  }

  @override
  String journeyPlacesAndSpace(String list) {
    return '$list und das All';
  }

  @override
  String get journeyRegionAmericas => 'Amerika';

  @override
  String get journeyRegionEurope => 'Europa';

  @override
  String get journeyRegionAsia => 'Asien';

  @override
  String get journeyRegionOceania => 'Ozeanien';

  @override
  String get journeyRegionAfrica => 'Afrika';

  @override
  String get journeyRegionMiddleEast => 'Nahost';

  @override
  String get journeyTopics => 'Themen';

  @override
  String journeyMet(int n) {
    return '$n entdeckt';
  }

  @override
  String journeyTopicsMost(int n, String subject) {
    return '$n davon in $subject';
  }

  @override
  String get journeyWords => 'Begriffe';

  @override
  String journeyNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n neue',
      one: '1 neuer',
    );
    return '$_temp0';
  }

  @override
  String get anotherOne => 'Noch eine';

  @override
  String answerIs(String said) {
    return 'Antwort: $said';
  }

  @override
  String get answeredAlready => 'Schon beantwortet';

  @override
  String get anyCard => 'Jedes Fach, jedes Regal, eine Karte';

  @override
  String betN(int n) {
    return '$n setzen';
  }

  @override
  String get betWord => 'Setzen';

  @override
  String get biggerLabel => 'Größer';

  @override
  String get biggerYouGotIt => 'Größer · richtig';

  @override
  String cameBackAfterDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nach $n Tagen',
      one: 'Nach einem Tag',
    );
    return '$_temp0';
  }

  @override
  String get cameBackAfterWeek => 'Nach einer Woche';

  @override
  String cameBackAfterWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nach $n Wochen',
      one: 'Nach einer Woche',
    );
    return '$_temp0';
  }

  @override
  String get check => 'Prüfen';

  @override
  String closerDone(String said, int right, int steps) {
    return 'Es sind $said. $right von $steps richtig.';
  }

  @override
  String closerNoLess(String v) {
    return 'Nein: weniger als $v.';
  }

  @override
  String closerNoMore(String v) {
    return 'Nein: mehr als $v.';
  }

  @override
  String get closerStart => 'Drei Schritte, um es einzukreisen.';

  @override
  String closerYesLess(String v) {
    return 'Richtig: weniger als $v.';
  }

  @override
  String closerYesMore(String v) {
    return 'Richtig: mehr als $v.';
  }

  @override
  String get didYouKnow => 'Wusstest du\'s?';

  @override
  String get didYouKnowLine =>
      'Dreh sie um, dann: neu für dich, oder wusstest du\'s?';

  @override
  String get dragToSet => 'Zum Einstellen ziehen';

  @override
  String get dykAgain => 'Nochmal';

  @override
  String dykKnew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kanntest du',
      one: '1 kanntest du',
      zero: 'Keine kanntest du',
    );
    return '$_temp0';
  }

  @override
  String dykNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n neu für dich',
      one: '1 neu für dich',
      zero: 'Heute nichts Neues',
    );
    return '$_temp0';
  }

  @override
  String get eraShortAncient => 'Antike';

  @override
  String get eraShortEarlyModern => '1500–1800';

  @override
  String get eraShortMedieval => 'Mittelalter';

  @override
  String get eraShortNineteenth => '1800er';

  @override
  String get eraShortRecent => '2000er';

  @override
  String get eraShortTwentieth => '1900er';

  @override
  String get fewCards => 'In ein paar Karten';

  @override
  String get fewCardsLine => 'Wenn eine Karte nicht reicht, um es zu erklären';

  @override
  String get firstLabel => 'Seit';

  @override
  String get forYouNow => 'Für dich, jetzt';

  @override
  String get hardBadge => 'Schwer';

  @override
  String hidesIn(String where) {
    return 'Thema: $where';
  }

  @override
  String get howSure => 'Wie sicher bin ich, und warum?';

  @override
  String inRange(int pts, String said) {
    return 'Getroffen: +$pts Punkte. Es sind $said.';
  }

  @override
  String inYourMoves(int n) {
    return 'In deinen Zügen · $n×';
  }

  @override
  String itIs(String said) {
    return 'Es sind $said.';
  }

  @override
  String get knewIt => 'Wusste ich';

  @override
  String get less => 'Weniger';

  @override
  String get lookFirst =>
      'Schau dir die Grafik an, bevor du der Schlagzeile glaubst.';

  @override
  String minutesLabel(int n) {
    return '$n Min.';
  }

  @override
  String missedRange(String said) {
    return 'Daneben: Es sind $said.';
  }

  @override
  String get modeBigger => 'Was ist größer?';

  @override
  String get modeCloser => 'Immer näher';

  @override
  String get modePick => 'Wähle eine';

  @override
  String get modeRange => 'Setz auf einen Bereich';

  @override
  String get modeSlide => 'Schieb es';

  @override
  String get modeStake => 'Platziere deinen Einsatz';

  @override
  String get monthShelfLine => 'Jeden Monat ein neues Fach, für alle gleich';

  @override
  String moodMeta(int cards, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards Karten',
      one: '1 Karte',
    );
    return '$_temp0 · $minutes Min.';
  }

  @override
  String get moodTime => 'Deine Zeit';

  @override
  String get moodTitle => 'Deine Stimmung, deine Minuten';

  @override
  String get moodTone => 'Ton';

  @override
  String get more => 'Mehr';

  @override
  String moreOrLess(String v) {
    return 'Mehr oder weniger als $v?';
  }

  @override
  String get moveComparedToWhat => 'Viel oder wenig?';

  @override
  String get moveComparedToWhatLine =>
      '„Plus 30 %“ sagt nichts, solange du nicht weißt: verglichen womit?';

  @override
  String get askingTitle => 'Eine Frage aus jedem Fach';

  @override
  String askingIn(String subject) {
    return 'Fragen zu $subject';
  }

  @override
  String get askingLine => 'Für alle gleich. Erst antworten, dann das Warum';

  @override
  String get moveSampling => 'Wer fehlt in den Daten?';

  @override
  String get moveSamplingLine =>
      'Jede Statistik zählt manche Menschen und übersieht andere. Wer fehlt, kann die Antwort umdrehen';

  @override
  String nOfM(int at, int of) {
    return '$at von $of';
  }

  @override
  String get newMove => 'Neu für dich';

  @override
  String get newToMe => 'Neu für mich';

  @override
  String get notEnoughPoints => 'Nicht genug Punkte';

  @override
  String get notSureLine => 'Eine Karte von irgendwo in Astute';

  @override
  String get notSureTitle => 'Weißt du nicht, wo du anfangen sollst?';

  @override
  String get openWord => 'Öffnen';

  @override
  String get pickOneFirst => 'Erst eine wählen';

  @override
  String rangeWidth(int w, int pts) {
    return '±$w · $pts P.';
  }

  @override
  String get rightLastTime => 'Letztes Mal richtig';

  @override
  String get sayFalse => 'Falsch';

  @override
  String get sayTrue => 'Wahr';

  @override
  String get seriesAnchors => 'Erste Eindrücke';

  @override
  String get seriesGrowth => 'Zahlen, die davonlaufen';

  @override
  String seriesMeta(int n, int m) {
    return '$n Karten · etwa $m Min.';
  }

  @override
  String get seriesOdds => 'Wahrscheinlichkeiten, die lügen';

  @override
  String get seriesRetold => 'Geschichte, neu erzählt';

  @override
  String seriesStrand(String name) {
    return '$name, in ein paar Karten';
  }

  @override
  String get seriesStudies => 'Warum Studien täuschen';

  @override
  String showAllN(int n) {
    return 'Alle $n zeigen';
  }

  @override
  String get showFewer => 'Weniger zeigen';

  @override
  String get sixtyAgain => 'Nochmal spielen';

  @override
  String sixtyIn(int s) {
    return 'in $s Sekunden';
  }

  @override
  String get sixtyLine => 'Acht Mal wahr oder falsch. Hör auf dein Bauchgefühl';

  @override
  String get sixtyPerfect => 'Alle acht richtig.';

  @override
  String sixtyScore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bisher $n richtig',
      one: 'Bisher 1 richtig',
      zero: 'Noch keine richtig',
    );
    return '$_temp0';
  }

  @override
  String get sixtySecondsFor => 'Sekunden für acht\nMal wahr oder falsch';

  @override
  String sixtySecondsLeft(int s) {
    return '$s s';
  }

  @override
  String get sixtyStart => 'Los';

  @override
  String get sixtyTimeUp => 'bevor die Zeit ablief';

  @override
  String get sixtyTitle => 'Sechzig Sekunden';

  @override
  String slideOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte daneben.',
      one: '1 Punkt daneben.',
      zero: 'Genau getroffen.',
    );
    return '$_temp0';
  }

  @override
  String get stakeLabel => 'Einsatz';

  @override
  String stepOf(int at, int of) {
    return 'Schritt $at von $of';
  }

  @override
  String get surpriseMe => 'Überrasch mich';

  @override
  String get tapIfBigger => 'Tippen, wenn größer';

  @override
  String get tapToTurn => 'Tippen zum Umdrehen';

  @override
  String get tfRight => 'Richtig. Öffne sie für das Warum.';

  @override
  String tfWrong(String side) {
    return 'Es ist $side. Öffne sie für das Warum.';
  }

  @override
  String theAnswer(String said) {
    return 'Die Antwort: $said.';
  }

  @override
  String leanHint(String or) {
    return 'Schieb das „$or“ dorthin, wo du stehst';
  }

  @override
  String leanHow(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '1': 'ein wenig',
      '2': 'alles in allem',
      '3': 'entschieden',
      'other': 'voll und ganz',
    });
    return '$_temp0';
  }

  @override
  String leanSays(String side, String how) {
    return '$side, $how';
  }

  @override
  String leanTook(String side) {
    return 'Du hast $side gewählt';
  }

  @override
  String leanVerdict(String says) {
    return '$says. Öffne sie für die Gegenseite.';
  }

  @override
  String get spotTitle => 'Finde die falsche';

  @override
  String get spotLine => 'Vier Behauptungen. Drei sind wahr, eine ist falsch.';

  @override
  String get spotPrompt => 'Tippe auf die, die du für falsch hältst';

  @override
  String get spotConfirm => 'Das ist die falsche';

  @override
  String get spotFound => 'Gefunden. Die anderen drei sind wahr.';

  @override
  String get spotMissed =>
      'Nicht diese: Sie ist wahr. Die falsche ist durchgestrichen.';

  @override
  String get spotWhy => 'Tippe auf eine, um zu lesen, warum';

  @override
  String get spotYours => 'Deine Wahl';

  @override
  String get todayLabel => 'Heute';

  @override
  String get toneCurious => 'Neugierig';

  @override
  String get toneLight => 'Leicht';

  @override
  String get toneSerious => 'Ernst';

  @override
  String get toneTough => 'Knifflig';

  @override
  String get unmaskBack => 'Wie veröffentlicht zeigen';

  @override
  String get unmaskFlipped => 'Richtig herum drehen';

  @override
  String get unmaskLine => 'Gleiche Zahlen, anderes Bild';

  @override
  String get unmaskStretched => 'Faire Skala nehmen';

  @override
  String get unmaskTitle => 'Entlarve die Grafik';

  @override
  String get unmaskTotals => 'Den Vergleich fair machen';

  @override
  String get unmaskTruncated => 'Achse bei null beginnen';

  @override
  String get unmaskWindow => 'Ganze Reihe zeigen';

  @override
  String get unmaskMisleadTitle => 'Grafiken, die täuschen';

  @override
  String get unmaskMisleadLine =>
      'Die Zahlen stimmen. Der Trick steckt in der Zeichnung.';

  @override
  String get unmaskAsk => 'Diese Grafik täuscht. Siehst du, wie?';

  @override
  String get unmaskShowTrick => 'Trick zeigen';

  @override
  String get unmaskHideTrick => 'Trick verbergen';

  @override
  String get unmaskOriginal => 'Original';

  @override
  String get unmaskCorrected => 'Korrigiert';

  @override
  String unmaskTrickTruncated(String from) {
    return 'Die Achse beginnt bei $from, nicht bei null.';
  }

  @override
  String unmaskTrickZoomed(String low, String high) {
    return 'Die Achse reicht nur von $low bis $high, so wirkt eine kleine Änderung riesig.';
  }

  @override
  String unmaskTrickWide(String low, String high) {
    return 'Die Achse reicht von $low bis $high, so wirkt eine echte Änderung flach.';
  }

  @override
  String unmaskTrickWindow(String shown, String all) {
    return 'Gezeigt wird nur $shown, die Daten reichen aber über $all.';
  }

  @override
  String get unmaskTrickTotals =>
      'Verglichen werden rohe Summen statt eines fairen Maßes.';

  @override
  String get unmaskTrickFlippedRise =>
      'Die Achse steht auf dem Kopf, so sieht ein Anstieg wie ein Rückgang aus.';

  @override
  String get unmaskTrickFlippedFall =>
      'Die Achse steht auf dem Kopf, so sieht ein Rückgang wie ein Anstieg aus.';

  @override
  String get whatIfTrue => 'Und wenn es stimmt?';

  @override
  String get whatIfTrueLine => 'Karten, die weiterwirken, wenn du sie schließt';

  @override
  String get whatYouBelieve => 'Was du glaubst';

  @override
  String get wrongLastTime => 'Letztes Mal falsch';

  @override
  String youLose(int n) {
    return 'Du verlierst $n.';
  }

  @override
  String youWin(int n) {
    return 'Du gewinnst $n.';
  }

  @override
  String get yourPick => 'Deine Wahl';

  @override
  String placeNearYou(String place) {
    return 'In deiner Nähe · $place';
  }

  @override
  String placeYourRegion(String place) {
    return 'Deine Region · $place';
  }

  @override
  String placeYourCountry(String place) {
    return 'Dein Land · $place';
  }

  @override
  String get sundayOneMore => 'Sonntag: eine mehr, für dich gewählt';

  @override
  String get whereYouLive => 'Wo du wohnst';

  @override
  String get whereYouLiveLine =>
      'Zuerst deine Stadt, dann deine Region, dann dein Land';

  @override
  String get whereYouLiveAsk =>
      'Karten über deine Stadt, deine Region und dein Land: höchstens eine am Tag, und dieses Regal. Gespeichert wird nur die Stadt, nie, wo genau du bist.';

  @override
  String get whereYouLiveSwitchOn => 'Einschalten';

  @override
  String get gateUpdateTitle => 'Astute aktualisieren';

  @override
  String gateUpdateLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Die neue wartet im App Store',
      'google': 'Die neue wartet bei Google Play',
      'other': 'Die neue wartet in deinem App-Store',
    });
    return 'Mit dieser Version geht es nicht weiter. $_temp0, und deine Karten und deine Serie kommen mit.';
  }

  @override
  String get gateUpdateButton => 'Aktualisieren';

  @override
  String get gateSoftTitle => 'Eine neue Version von Astute ist da';

  @override
  String gateSoftLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Sie wartet im App Store.',
      'google': 'Sie wartet bei Google Play.',
      'other': 'Sie wartet in deinem App-Store.',
    });
    return '$_temp0 Das Update dauert nur einen Moment, und deine Karten und deine Serie bleiben, wie sie sind.';
  }

  @override
  String get gateSoftLater => 'Später';

  @override
  String get gatePauseTitle => 'Astute macht eine kurze Pause';

  @override
  String get gatePauseLine =>
      'Wir bringen hinter den Kulissen etwas in Ordnung. Alles, was du gemacht hast, ist sicher. Versuch es gleich noch einmal.';

  @override
  String get gatePauseTrying => 'Neuer Versuch…';

  @override
  String get gatePauseStill =>
      'Immer noch Pause. Versuch es in ein paar Minuten noch einmal.';

  @override
  String purposeReadOrDoCount(int toDo, int toRead) {
    return '$toDo zum Mitmachen, $toRead zum Lesen';
  }

  @override
  String purposeShelfCount(int toDo, int toRead) {
    return '$toDo zum Mitmachen · $toRead zum Lesen';
  }

  @override
  String get purposeFilterToRead => 'Lesen';

  @override
  String get purposeFilterToDo => 'Mitmachen';

  @override
  String purposeVerb(String verb) {
    String _temp0 = intl.Intl.selectLogic(verb, {
      'trueFalse': 'Wahr oder falsch',
      'pick': 'Wähle eine',
      'typeNumber': 'Zahl eintippen',
      'bet': 'Tipp die Zahl',
      'side': 'Wähle eine Seite',
      'youFirst': 'Du zuerst',
      'moveIt': 'Schieb und schau',
      'whatNext': 'Was passiert dann?',
      'spotTrick': 'Finde den Trick',
      'drawIt': 'Zeichne es',
      'sortThem': 'Sortiere sie',
      'putInOrder': 'Bring sie in Reihenfolge',
      'holdIt': 'Halt gedrückt',
      'growSample': 'Stichprobe vergrößern',
      'askWhy': 'Frag warum',
      'sayPlainly': 'Sag es einfach',
      'pairUp': 'Bilde Paare',
      'followClues': 'Folge den Hinweisen',
      'look': 'Einfach schauen',
      'listen': 'Hör zu',
      'other': '$verb',
    });
    return '$_temp0';
  }

  @override
  String purposeVerbRead(int n) {
    return 'Lesen · $n Min.';
  }

  @override
  String get purposeCommitNote =>
      'Antworte hier und öffne dann die Karte, um zu sehen, ob es stimmte. Ein Tipp, auf den du dich festlegst, bleibt länger hängen.';

  @override
  String get purposeCommitTitle => 'Erst antworten';

  @override
  String get purposeCommitLine => 'Sag, was du denkst, dann öffne die Karte';

  @override
  String get purposeInYourHeadLine => 'Eine Zahl, die du im Kopf ausrechnest';

  @override
  String get purposeInYourHead => 'Im Kopf';

  @override
  String get purposeMoveKicker => 'Ein Zug';

  @override
  String purposeMoveNew(int points) {
    return 'Neu · +$points, sobald du ihn draufhast';
  }

  @override
  String purposeMoveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Basisraten',
      'survivorship': 'Überlebensirrtum',
      'regression': 'Regression zur Mitte',
      'confirmation': 'Bestätigung',
      'anchoring': 'Ankereffekt',
      'sampling': 'Stichprobe',
      'confounding': 'Störfaktor',
      'counterfactual': 'Im Vergleich wozu',
      'multipleComparisons': 'Viele Versuche',
      'availability': 'Verfügbarkeit',
      'sunkCost': 'Versunkene Kosten',
      'conjunction': 'Verknüpfung',
      'conditional': 'Bedingte Chancen',
      'independence': 'Unabhängigkeit',
      'coincidence': 'Zufall',
      'exponential': 'Exponentielles Wachstum',
      'reflection': 'Die schnelle Antwort',
      'simpson': 'Gesamtzahlen',
      'estimation': 'Schätzen',
      'computation': 'Ausrechnen',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Wie genau ein Test ist, ist nicht, wie wahrscheinlich es dich trifft',
      'survivorship': 'Die Daten, die du hast, sind die, die überlebt haben',
      'regression': 'Extreme kehren von selbst zur Mitte zurück',
      'confirmation': 'Nach einem Ja zu suchen ist kein Test',
      'anchoring': 'Die erste genannte Zahl verschiebt jede danach',
      'sampling':
          'Wer in der Stichprobe landet, entscheidet, was sie sagen kann',
      'confounding': 'Vielleicht verursacht etwas anderes beides',
      'counterfactual': 'Eine Veränderung sagt nichts ohne Vergleichsgruppe',
      'multipleComparisons': 'Teste genug Dinge, und eines besteht',
      'availability': 'Leicht vorstellbar heißt nicht häufig',
      'sunkCost':
          'Ausgegeben ist ausgegeben; entscheiden lässt sich nur der Rest',
      'conjunction':
          'Details machen eine Geschichte glaubhafter und unwahrscheinlicher',
      'conditional': 'Was man dir gesagt hat, ändert die Chancen',
      'independence': 'Der Zufall hat kein Gedächtnis',
      'coincidence': 'Seltenes wird häufig, wenn es viele Versuche gibt',
      'exponential': 'Für Verdopplung hat niemand ein Gefühl',
      'reflection': 'Die Antwort, die zuerst kommt, ist die zum Prüfen',
      'simpson': 'Ein Ganzes kann kippen, wohin kein Teil kippt',
      'estimation':
          'Zerlege das Unbeantwortbare in Dinge, die du schätzen kannst',
      'computation': 'Eine Aufgabe, die du wirklich zu Ende bringst',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveAsk(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Wie häufig war es überhaupt?',
      'survivorship': 'Was hat es nie in die Daten geschafft?',
      'regression': 'Kehrt da nur ein Extrem zurück?',
      'confirmation': 'Was würde mich widerlegen?',
      'anchoring': 'Welche Zahl kam zuerst?',
      'sampling': 'Wer wurde gezählt?',
      'confounding': 'Was könnte beides verursachen?',
      'counterfactual': 'Im Vergleich wozu?',
      'multipleComparisons': 'Wie viel wurde ausprobiert?',
      'availability': 'Ist es häufig oder nur leicht vorstellbar?',
      'sunkCost': 'Was bleibt von hier an noch zu entscheiden?',
      'conjunction': 'Macht jedes Detail es unwahrscheinlicher?',
      'conditional': 'Was ändert das, was ich weiß?',
      'independence': 'Ändert das letzte Ergebnis das nächste?',
      'coincidence': 'Wie viele Gelegenheiten gab es?',
      'exponential': 'Was passiert, wenn es sich noch einmal verdoppelt?',
      'reflection': 'Ist die erste Antwort die richtige?',
      'simpson': 'Neigt sich jeder Teil in dieselbe Richtung?',
      'estimation': 'Was kann ich unterwegs schätzen?',
      'computation': 'Kann ich es Schritt für Schritt ausrechnen?',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String get purposeStepAbove => 'Eine Stufe höher';

  @override
  String get purposeStepAboveLine => 'Schwerer als das, was du sonst liest';

  @override
  String purposeThinTitle(String subject) {
    return 'Am wenigsten gelesen: $subject';
  }

  @override
  String purposeThinLine(int percent, String subject) {
    return '$percent % von $subject gelesen, dein geringster Anteil';
  }

  @override
  String get purposeOtherSide => 'Die andere Seite';

  @override
  String get purposeOtherSideLine =>
      'Du hast dich entschieden. Hier ist das stärkste Gegenargument';

  @override
  String purposeYouSaid(String side) {
    return 'Du sagtest $side';
  }

  @override
  String purposeCaseFor(String side) {
    return 'Was für „$side“ spricht';
  }

  @override
  String get purposeMechanism => 'Der Mechanismus';

  @override
  String purposeMovingUpdated(String date) {
    return 'Aktualisiert am $date';
  }

  @override
  String get purposeMovingYears => 'Kann sich in ein paar Jahren ändern';

  @override
  String get purposeMovingMonths => 'Kann sich noch dieses Jahr ändern';

  @override
  String get purposeWhy => 'Ach, darum also';

  @override
  String get purposeWhyLine => 'Ein Mechanismus, erklärt, bis es klick macht';

  @override
  String purposeWhyBand(int n) {
    return 'Das Warum · $n Min.';
  }

  @override
  String get purposeMe => 'Das bin ich';

  @override
  String get purposeMeLine => 'Was du tust, ohne es zu merken';

  @override
  String get purposeMeFooter =>
      'Markiere die Karten, in denen du dich wiedererkennst.';

  @override
  String purposeMeMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten mit „Das bin ich“ markiert.',
      one: 'Eine Karte mit „Das bin ich“ markiert.',
    );
    return '$_temp0';
  }

  @override
  String get purposeAboutYou => 'Neu für mich, und über mich';

  @override
  String get purposeAboutYouLine =>
      'Dein Körper, deine Gesundheit, deine Chancen';

  @override
  String get purposeHeadline => 'In einer Schlagzeile';

  @override
  String get purposeHeadlineLine =>
      'Studien und Behauptungen, die besser klingen, als sie sind';

  @override
  String get purposeTheClaim => 'Die Behauptung';

  @override
  String get purposeNumber => 'In einer Zahl';

  @override
  String get purposeNumberLine =>
      'Chancen und Prozente, die einen zweiten Blick brauchen';

  @override
  String get purposeOutOfWhat => 'Von wie vielen?';

  @override
  String get purposeOffer => 'In einem Angebot';

  @override
  String get purposeOfferLine => 'Preise, Deals und wer wirklich zahlt';

  @override
  String get purposeArgument => 'In einem Argument';

  @override
  String get purposeArgumentLine => 'Wo das Denken ausrutscht';

  @override
  String purposeKeepHeading(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Eine Frage, die das meiste davon entlarvt',
      '2': 'Zwei Fragen, die das meiste davon entlarven',
      '3': 'Drei Fragen, die das meiste davon entlarven',
      '4': 'Vier Fragen, die das meiste davon entlarven',
      '5': 'Fünf Fragen, die das meiste davon entlarven',
      'other': '$n Fragen, die das meiste davon entlarven',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Geld',
      'work': 'Arbeit und Zeit',
      'clock': 'Zeit',
      'body': 'Dein Körper',
      'relationships': 'Beziehungen',
      'belief': 'Was du glaubst',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeQuestion(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Zahle ich für das, was ich wirklich nutze?',
      'work': 'Was würde mir den Start in morgen leichter machen?',
      'clock': 'Wohin geht meine Zeit wirklich?',
      'body': 'Stimmt noch, was ich über meinen Körper weiß?',
      'relationships':
          'Was brauchen die Menschen, die mir nahestehen, wirklich?',
      'belief': 'Wie sicher bin ich, und warum?',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeChip(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Geld',
      'work': 'Arbeit',
      'clock': 'Zeit',
      'body': 'Körper',
      'relationships': 'Beziehungen',
      'belief': 'Was ich glaube',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get purposeLifeAsk => 'Wozu willst du bessere Fragen?';

  @override
  String get purposeLifeFooter =>
      'Wähle beliebige, und die Karten dazu erscheinen hier.';

  @override
  String get purposeSpotTrick => 'Finde den Trick';

  @override
  String get purposeSpotTrickLine => 'Welche Frage würde ihn entlarven?';

  @override
  String get purposePlayed => 'Was du heute gespielt hast';

  @override
  String get purposePlayedOff => 'Punkte daneben, im Schnitt';

  @override
  String get purposePlayedTricks => 'Tricks entlarvt';

  @override
  String get purposePlayedAnswered => 'auf einem Regal beantwortet';

  @override
  String get purposePlayedFooter =>
      'Antworten auf einem Regal zählen in „Deine Reise“, wie die von Heute.';

  @override
  String purposeOf(int n, int of) {
    return '$n von $of';
  }

  @override
  String purposeSetRead(int n, int of) {
    return '$n von $of gelesen';
  }

  @override
  String purposeSetDone(int n) {
    return 'Alle $n gelesen. Neue kommen dazu, wenn das Regal wieder an der Reihe ist.';
  }

  @override
  String get purposeComplete => 'Komplett';

  @override
  String get purposeStampsFooter =>
      'Jede Karte, die du liest, bringt ihre Marke.';

  @override
  String get purposeSets => 'Deine Sammlungen';

  @override
  String get purposeSetsLine =>
      'Lesen zählt. Du musst nicht antworten, um eine Sammlung zu füllen.';

  @override
  String get purposeTomorrow => 'Morgen in den Regalen';

  @override
  String get purposeTomorrowLine =>
      'Die Regale wechseln jeden Tag. Diese kommen als Nächstes';

  @override
  String get purposeEnd => 'Hier endet Entdecken';

  @override
  String get purposeEndLine => 'Bis morgen';

  @override
  String get betsRangeTitle => 'Setz auf einen Bereich';

  @override
  String get betsRangeLine =>
      'Je enger du gehst, desto mehr bringt es, wenn du richtig liegst';

  @override
  String betsRangeWidth(int w, int pts) {
    return '±$w · $pts P.';
  }

  @override
  String get betsBet => 'Setzen';

  @override
  String betsInRange(int pts, String said) {
    return 'Getroffen: +$pts Punkte. Es sind $said.';
  }

  @override
  String betsMissedRange(String said) {
    return 'Daneben: Es sind $said.';
  }

  @override
  String get betsYourGuess => 'Deine Schätzung';

  @override
  String get betsAnsweredAlready => 'Schon beantwortet';

  @override
  String get betsOpenCard => 'Karte öffnen';

  @override
  String betsWalletSays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Punkte heute',
      one: 'Noch 1 Punkt heute',
    );
    return '$_temp0';
  }

  @override
  String get betsSlipTitle => 'Dein Wettschein';

  @override
  String betsSlipToday(String points) {
    return '$points heute';
  }

  @override
  String get betsSlipEmpty =>
      'Noch keine Wetten. Jede, die du platzierst, landet hier.';

  @override
  String get betsSlipTipTwice =>
      'Geh eng, wenn du sicher bist: Es bringt doppelt so viel.';

  @override
  String get betsSlipTipThrice =>
      'Geh eng, wenn du sicher bist: Es bringt dreimal so viel.';

  @override
  String betsSlipTipTimes(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: 'Geh eng, wenn du sicher bist: Es bringt $times-mal so viel.',
    );
    return '$_temp0';
  }

  @override
  String betsSlipNarrow(int right, int n) {
    return 'Enge Wetten richtig: $right von $n.';
  }

  @override
  String betsSlipSure(int right, int n, int pct) {
    return '$right von $n richtig, bei durchschnittlich $pct % Sicherheit.';
  }

  @override
  String get betsRight => 'Richtig';

  @override
  String get betsWrong => 'Falsch';

  @override
  String betsOneIn(String n) {
    return '1 von $n';
  }

  @override
  String get betsOneInLabel => '1 von';

  @override
  String betsScore(int right, int steps) {
    return '$right von $steps';
  }

  @override
  String betsScoreSentence(int right, int steps) {
    return '$right von $steps richtig.';
  }

  @override
  String get betsStakeTitle => 'Platziere deinen Einsatz';

  @override
  String betsStakeLine(int points) {
    return '$points Punkte am Tag. Gewinnst du, verdoppelst du deinen Einsatz';
  }

  @override
  String get betsStakeLabel => 'Einsatz';

  @override
  String betsBetN(int n) {
    return '$n setzen';
  }

  @override
  String get betsPickFirst => 'Erst eine wählen';

  @override
  String get betsNotEnough => 'Nicht genug Punkte';

  @override
  String betsWin(int n) {
    return 'Du gewinnst $n.';
  }

  @override
  String betsLose(int n) {
    return 'Du verlierst $n.';
  }

  @override
  String betsYouWereSure(int pct) {
    return 'Du warst dir zu $pct % sicher.';
  }

  @override
  String get betsFriendTitle => 'Wette mit Freunden';

  @override
  String get betsFriendLine =>
      'Schick eine Frage und vergleicht dann eure Schätzungen';

  @override
  String get betsFriendNote =>
      'Deine Schätzung bleibt auf deinem Handy. Die Karte kommt mit ihrer Antwort an, also frag zuerst nach der anderen Schätzung.';

  @override
  String betsFriendNoteSaid(String said) {
    return 'Du hast $said gesagt. Die Karte kommt mit ihrer Antwort an, also frag zuerst nach der anderen Schätzung.';
  }

  @override
  String get betsFriendSend => 'An Freunde senden';

  @override
  String get betsFriendCopy => 'Frage kopieren';

  @override
  String get betsFriendCopied => 'Frage kopiert';

  @override
  String get betsFriendAsk => 'Was meinst du?';

  @override
  String get betsNumberTitle => 'Deine Zahl';

  @override
  String get betsNumberLine =>
      'Stell sie ein, leg sie fest, sieh, wie weit du daneben lagst';

  @override
  String get betsLock => 'Bestätigen';

  @override
  String get betsSpotOn => 'Genau getroffen.';

  @override
  String betsCloseEnough(String by) {
    return 'Nah genug: $by daneben.';
  }

  @override
  String betsOffBy(String by) {
    return '$by daneben.';
  }

  @override
  String get betsYou => 'du';

  @override
  String get betsAnswer => 'Antwort';

  @override
  String get betsBiggerTitle => 'Was ist größer?';

  @override
  String get betsBiggerLine =>
      'Zwei Zahlen, die man ausrechnen kann. Tippe auf die größere';

  @override
  String get betsTapIfBigger => 'Tippen, wenn größer';

  @override
  String get betsBiggerGotIt => 'Größer · richtig';

  @override
  String get betsBigger => 'Größer';

  @override
  String get betsYourPick => 'Deine Wahl';

  @override
  String get betsOr => 'oder';

  @override
  String get betsBiggerFoot =>
      'Jede Zahl ist die Antwort einer Karte. Nach deiner Wahl öffnet ein Tippen ihre Karte.';

  @override
  String betsBiggerScore(int right, int n) {
    return '$right von $n richtig.';
  }

  @override
  String get betsCloserTitle => 'Immer näher';

  @override
  String betsCloserLine(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Zwei Schritte mit mehr oder weniger, um die Zahl einzukreisen',
      '3': 'Drei Schritte mit mehr oder weniger, um die Zahl einzukreisen',
      '4': 'Vier Schritte mit mehr oder weniger, um die Zahl einzukreisen',
      '5': 'Fünf Schritte mit mehr oder weniger, um die Zahl einzukreisen',
      'other':
          '$steps Schritte mit mehr oder weniger, um die Zahl einzukreisen',
    });
    return '$_temp0';
  }

  @override
  String betsCloserStart(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Zwei Schritte, um es einzukreisen.',
      '3': 'Drei Schritte, um es einzukreisen.',
      '4': 'Vier Schritte, um es einzukreisen.',
      '5': 'Fünf Schritte, um es einzukreisen.',
      'other': '$steps Schritte, um es einzukreisen.',
    });
    return '$_temp0';
  }

  @override
  String betsMoreOrLess(String v) {
    return 'Mehr oder weniger als $v?';
  }

  @override
  String betsStepOf(int at, int of) {
    return 'Schritt $at von $of';
  }

  @override
  String get betsMore => 'Mehr';

  @override
  String get betsLess => 'Weniger';

  @override
  String betsCloserYesMore(String v) {
    return 'Richtig: mehr als $v.';
  }

  @override
  String betsCloserYesLess(String v) {
    return 'Richtig: weniger als $v.';
  }

  @override
  String betsCloserNoMore(String v) {
    return 'Daneben: mehr als $v.';
  }

  @override
  String betsCloserNoLess(String v) {
    return 'Daneben: weniger als $v.';
  }

  @override
  String betsCloserExact(String said) {
    return 'Es sind genau $said.';
  }

  @override
  String betsCloserDone(String said, int right, int steps) {
    return 'Es sind $said. $right von $steps richtig.';
  }

  @override
  String get betsMagnitudeTitle => 'Größenordnungen';

  @override
  String get betsMagnitudeLine =>
      'Zehn, tausend oder eine Million? Wähl die Größe';

  @override
  String get betsMagnitudeRight => 'Richtige Größenordnung.';

  @override
  String betsMagnitudeOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Um $n Größenordnungen daneben.',
      one: 'Um 1 Größenordnung daneben.',
    );
    return '$_temp0';
  }

  @override
  String get betsDayTitle => 'Die Wette des Tages';

  @override
  String get betsDayLine =>
      'Bestätige deine Schätzung und sieh, wie weit du daneben lagst';

  @override
  String get betsDayTag => 'Wette des Tages';

  @override
  String get betsDayTagSame => 'Wette des Tages · für alle dieselbe';

  @override
  String get betsLockIn => 'Bestätigen';

  @override
  String betsItIs(String said) {
    return 'Es sind $said.';
  }

  @override
  String betsPointsOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Prozentpunkte daneben.',
      one: '1 Prozentpunkt daneben.',
      zero: 'Genau getroffen.',
    );
    return '$_temp0';
  }

  @override
  String screensQuoted(String text) {
    return '„$text“';
  }

  @override
  String get screensExpertTitle => 'Denk wie ein Experte';

  @override
  String get screensExpertLine =>
      'Die Frage, die jeder von ihnen immer stellt, und die Karten, bei denen sie zählt';

  @override
  String get screensExpertStatistician => 'Statistiker';

  @override
  String get screensExpertStatisticianAs => 'Denk wie ein Statistiker';

  @override
  String get screensExpertStatisticianAsks =>
      'Verglichen womit, und von wie vielen?';

  @override
  String get screensExpertEconomist => 'Ökonom';

  @override
  String get screensExpertEconomistAs => 'Denk wie ein Ökonom';

  @override
  String get screensExpertEconomistAsks =>
      'Wer zahlt, und worauf verzichtet man dafür?';

  @override
  String get screensExpertHistorian => 'Historiker';

  @override
  String get screensExpertHistorianAs => 'Denk wie ein Historiker';

  @override
  String get screensExpertHistorianAsks => 'Was wusste man damals?';

  @override
  String get screensExpertDoctor => 'Arzt';

  @override
  String get screensExpertDoctorAs => 'Denk wie ein Arzt';

  @override
  String get screensExpertDoctorAsks =>
      'Wie häufig ist es, und was könnte es sonst sein?';

  @override
  String get screensExpertScientist => 'Wissenschaftler';

  @override
  String get screensExpertScientistAs => 'Denk wie ein Wissenschaftler';

  @override
  String get screensExpertScientistAsks =>
      'Woran würden wir merken, dass es falsch ist?';

  @override
  String get screensDotsTitle => 'Verbinde die Punkte';

  @override
  String get screensDotsLine =>
      'Wähl ein Fach und sieh, wo es die anderen trifft';

  @override
  String screensDotsMeets(int subjects, int cards) {
    String _temp0 = intl.Intl.pluralLogic(
      subjects,
      locale: localeName,
      other: 'Trifft $subjects Fächer',
      one: 'Trifft 1 Fach',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'in $cards Karten',
      one: 'in 1 Karte',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get screensDotsWhere => 'Wo sie sich treffen';

  @override
  String get screensDotsWhereLine => 'Eine Frage, zwei Blickwinkel';

  @override
  String get screensAskTitle => 'Was willst du verstehen?';

  @override
  String get screensAskHint => 'Frag irgendwas, oder tipp ein Wort';

  @override
  String get screensAskTry => 'Probier mal';

  @override
  String get screensAskClear => 'Frage löschen';

  @override
  String screensAskFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten beantworten sie',
      one: '1 Karte beantwortet sie',
    );
    return '$_temp0';
  }

  @override
  String get screensAskNone => 'Noch keine Karte dazu';

  @override
  String get screensAskNoneLine =>
      'Behalte die Frage. Sobald eine Karte sie beantwortet, findest du die Karte hier, unter der Frage.';

  @override
  String get screensAskKeep => 'Frage behalten';

  @override
  String get screensAskKept => 'Behalten';

  @override
  String get screensAskedTitle => 'Deine Fragen';

  @override
  String get screensAskedLine => 'Und die Karten, die sie beantwortet haben';

  @override
  String get screensAskedAnswered => 'Beantwortet';

  @override
  String get screensAskedWaiting =>
      'Noch beantwortet keine Karte sie. Sobald eine es tut, findest du sie hier.';

  @override
  String get screensAskedForget => 'Diese Frage vergessen';

  @override
  String get screensAskedForgotten => 'Frage vergessen';

  @override
  String get screensWhyTitle => 'Frag weiter nach dem Warum';

  @override
  String get screensWhyLine => 'Jede Antwort wirft die nächste Frage auf';

  @override
  String get screensWhyAsk => 'Warum?';

  @override
  String screensWhyBottom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal warum gefragt.',
      one: 'Einmal warum gefragt.',
    );
    return '$_temp0 Tiefer geht es hier nicht.';
  }

  @override
  String get screensWhyAgain => 'Von vorn';

  @override
  String get screensWhyHoles => 'Weitere Kaninchenbauten';

  @override
  String get screensWhyHolesLine => 'Jeder führt ein paar Warums in die Tiefe';

  @override
  String screensWhyCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Warums',
      one: '1 Warum',
    );
    return '$_temp0';
  }

  @override
  String get screensWhyDeeper => 'Tiefer graben';

  @override
  String screensWhySource(String source) {
    return 'Quelle: $source';
  }

  @override
  String screensWhyDepth(int at, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      at,
      locale: localeName,
      other: '$at Warums',
      one: '1 Warum',
    );
    return '$_temp0 von $of';
  }

  @override
  String get screensTimeTitle => 'Durch die Zeit';

  @override
  String get screensTimeLine =>
      'Eine Epoche nach der anderen, bis heute. Zieh, um zu reisen';

  @override
  String get screensTimeCaption =>
      'Jahre vor heute. Jeder Strich reicht zehnmal weiter zurück.';

  @override
  String get screensTimeNow => 'Heute';

  @override
  String get screensTimeEarlier => 'Weiter zurück';

  @override
  String get screensTimeLater => 'Näher an heute';

  @override
  String get screensEraAncient => 'Die Antike';

  @override
  String get screensEraAncientWhen => 'Vor 500';

  @override
  String get screensEraMedieval => 'Das Mittelalter';

  @override
  String get screensEraMedievalWhen => '500 bis 1500';

  @override
  String get screensEraEarlyModern => 'Die Frühe Neuzeit';

  @override
  String get screensEraEarlyModernWhen => '1500 bis 1800';

  @override
  String get screensEraNineteenth => 'Das 19. Jahrhundert';

  @override
  String get screensEraNineteenthWhen => '1800 bis 1900';

  @override
  String get screensEraTwentieth => 'Das letzte Jahrhundert';

  @override
  String get screensEraTwentiethWhen => '1900 bis 2000';

  @override
  String get screensEraRecent => 'Dieses Jahrhundert';

  @override
  String get screensEraRecentWhen => 'Seit 2000';

  @override
  String get screensMindTitle => 'Lass dich umstimmen';

  @override
  String get screensMindLine =>
      'Sag vor dem Lesen, wo du stehst, und danach noch einmal';

  @override
  String get screensMindClaim => 'Behauptung';

  @override
  String get screensMindBefore => 'Vor dem Lesen';

  @override
  String get screensMindTap => 'Tipp an, wo du stehst';

  @override
  String get screensMindKnow => 'Was wir wissen';

  @override
  String get screensMindNow => 'Und jetzt?';

  @override
  String get screensMindAgain => 'Tipp noch einmal';

  @override
  String screensMindLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '0': 'Stimme gar nicht zu',
      '1': 'Stimme nicht zu',
      '2': 'Weiß nicht',
      '3': 'Stimme zu',
      'other': 'Stimme voll zu',
    });
    return '$_temp0';
  }

  @override
  String screensMindToward(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Du bist $n Schritte auf die Belege zugegangen.',
      one: 'Du bist 1 Schritt auf die Belege zugegangen.',
    );
    return '$_temp0';
  }

  @override
  String get screensMindSame =>
      'Wie vorher. Eine Karte ist eben nur eine Karte.';

  @override
  String get screensMindAlready =>
      'Du warst schon vor dem Lesen auf der Seite der Belege.';

  @override
  String get screensMindAway =>
      'Du hast dich von den Belegen entfernt. Lies die Karte lieber noch einmal.';

  @override
  String get screensMindFirst =>
      'Sag zuerst, wo du stehst. Ein Tipp, vor dem Lesen.';

  @override
  String screensMindChanged(int changed, int total) {
    return 'Du hast deine Meinung bei $changed von $total geändert.';
  }

  @override
  String get screensMindFoot =>
      'Eine geänderte Meinung heißt: Die Karte hat ihre Arbeit getan.';

  @override
  String get screensSayTitle => 'Sag\'s heute Abend';

  @override
  String get screensSayLine =>
      'Ein Satz fürs Abendessen. Tipp, sobald du ihn gesagt hast';

  @override
  String get screensSayTonight => 'Der Satz für heute Abend';

  @override
  String get screensSaySaid => 'Hab ich gesagt';

  @override
  String get screensSayDone => 'Gesagt';

  @override
  String screensSayWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Diese Woche hast du $n Sätze gesagt.',
      one: 'Diese Woche hast du 1 Satz gesagt.',
      zero: 'Diese Woche noch nichts gesagt.',
    );
    return '$_temp0';
  }

  @override
  String get screensSayCounts =>
      'Jeder Satz, den du sagst, zählt auch für die Top der Woche.';

  @override
  String get screensFrontName => 'The Astute';

  @override
  String get screensFrontEdition => 'Heutige Ausgabe';

  @override
  String get screensFrontSame => 'Für alle gleich';

  @override
  String get screensFrontLead => 'Aufmacher';

  @override
  String get screensFrontNumbers => 'In Zahlen';

  @override
  String get screensFrontCorrections => 'Berichtigungen';

  @override
  String get screensFrontPuzzle => 'Das Rätsel des Tages';

  @override
  String get screensFrontEnd => 'Das war die heutige Ausgabe';

  @override
  String get screensFrontTomorrow => 'Die von morgen erscheint am Morgen';

  @override
  String exploreDayRead(int read, int of) {
    return 'Heute: $read von $of gelesen';
  }

  @override
  String exploreDayLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'noch $n',
      one: 'noch 1',
    );
    return '$_temp0';
  }

  @override
  String get exploreDayDone => 'alle gelesen';

  @override
  String get exploreDayOpen => 'Zu den Karten von heute';

  @override
  String get exploreGameNone =>
      'Gerade gibt es hier nichts zu spielen. Komm morgen wieder.';

  @override
  String get challengesTitle => 'Herausforderungen';

  @override
  String get challengesLine =>
      'Kurze Übungen in Urteilskraft und Schätzung, je ein paar Minuten.';

  @override
  String challengesPage(int n, int of) {
    return 'Seite $n von $of';
  }

  @override
  String get gamePlay => 'Beginnen';

  @override
  String get sixtyRules =>
      'Acht Behauptungen, wahr oder falsch, in einer Minute. Gemessen wird, wie gut du unter Zeitdruck urteilst – so beurteilen wir das meiste, was wir lesen.';

  @override
  String get sixtyReview => 'Die acht Behauptungen';

  @override
  String get gameRight => 'Richtig';

  @override
  String get gameWrong => 'Daneben';

  @override
  String get gameUnanswered => 'Keine Antwort';

  @override
  String get gameNext => 'Nächste Herausforderung';

  @override
  String sixtyShareHead(String date) {
    return 'Astute · Sechzig Sekunden · $date';
  }

  @override
  String sixtyShareScore(int n, int of, int s) {
    return '$n von $of richtig · $s s';
  }

  @override
  String sixtySecondsLeftLabel(int s) {
    String _temp0 = intl.Intl.pluralLogic(
      s,
      locale: localeName,
      other: 'Noch $s Sekunden',
      one: 'Noch 1 Sekunde',
    );
    return '$_temp0';
  }

  @override
  String get gameReview => 'Die Karten';

  @override
  String get gameTomorrow => 'Neue Runde morgen';

  @override
  String get gameContinue => 'Fortsetzen';

  @override
  String gameShareHead(String game, String date) {
    return 'Astute · $game · $date';
  }

  @override
  String gameShareScore(int n, int of) {
    return '$n von $of richtig';
  }

  @override
  String gameCardsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten heute',
      one: '1 Karte heute',
    );
    return '$_temp0';
  }

  @override
  String get gameAllRight => 'Alle richtig.';

  @override
  String gamePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte',
      one: '1 Punkt',
    );
    return '$_temp0';
  }

  @override
  String get gameSeeResult => 'Zum Ergebnis';

  @override
  String get gameNextCard => 'Weiter';

  @override
  String get spotOnce => 'Eine Wahl pro Tag';

  @override
  String get spotGotIt => 'Du hast die falsche gefunden.';

  @override
  String get spotMissedIt => 'Nicht die: Sie ist wahr.';

  @override
  String get tfRules =>
      'Behauptungen, bei denen die meisten danebenliegen. Sag wahr oder falsch, dann lies, warum. Gemessen wird dein Urteil: zu unterscheiden, was stimmt und was nur offensichtlich scheint.';

  @override
  String get inOrderTitle => 'Der Reihe nach';

  @override
  String get inOrderRules =>
      'Vier Momente aus den Karten, ohne ihre Jahreszahl, in die Reihenfolge zu bringen, in der sie geschahen. Gemessen wird dein Sinn für Chronologie, die erste Probe jeder Erklärung: Eine Ursache kommt vor ihrer Wirkung.';

  @override
  String get inOrderFirst => 'Tippe auf den Moment, der zuerst kam.';

  @override
  String get inOrderNext => 'Jetzt auf den, der danach kam.';

  @override
  String get inOrderReady => 'Alle gesetzt.';

  @override
  String get inOrderCheck => 'Reihenfolge prüfen';

  @override
  String inOrderPlaced(int n) {
    return 'Auf Platz $n';
  }

  @override
  String inOrderYours(int n) {
    return 'Dein Platz: $n';
  }

  @override
  String get inOrderPerfect => 'Alle am richtigen Platz.';

  @override
  String get timeGap => 'ein fehlendes Jahr';

  @override
  String get whatYearTitle => 'Welches Jahr?';

  @override
  String get whatYearRules =>
      'Drei Momente, ohne ihre Jahreszahl. Stell für jeden das Jahr ein: Je näher, desto mehr Punkte, bis zu zehn. Gemessen wird dein Gespür dafür, wann etwas geschah.';

  @override
  String whatYearPoints(int n, int of) {
    return '$n von $of Punkten';
  }

  @override
  String get whatYearPerfect => 'Jedes Jahr genau richtig.';

  @override
  String whatYearOffInAll(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Insgesamt $n Jahre daneben.',
      one: 'Insgesamt 1 Jahr daneben.',
    );
    return '$_temp0';
  }

  @override
  String whatYearSaid(String guess, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Du sagtest $guess · $points Punkte',
      one: 'Du sagtest $guess · 1 Punkt',
    );
    return '$_temp0';
  }

  @override
  String whatYearOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Jahre daneben',
      one: '1 Jahr daneben',
    );
    return '$_temp0';
  }

  @override
  String whatYearEarlier(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Jahre früher',
      one: '1 Jahr früher',
    );
    return '$_temp0';
  }

  @override
  String whatYearLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Jahre später',
      one: '1 Jahr später',
    );
    return '$_temp0';
  }

  @override
  String get whatYearDial => 'Jahr';

  @override
  String get beforeAfterTitle => 'Davor oder danach?';

  @override
  String get beforeAfterRules =>
      'Sechs Momente, einer nach dem anderen. Sag, ob jeder vor oder nach dem darüber geschah. Gemessen wird dein Sinn für Abfolgen.';

  @override
  String get beforeAfterBefore => 'Davor';

  @override
  String get beforeAfterAfter => 'Danach';

  @override
  String beforeAfterAsk(String year) {
    return 'Vor oder nach $year?';
  }

  @override
  String beforeAfterSaidBefore(String year) {
    return 'Du hast gesagt: vor $year';
  }

  @override
  String beforeAfterSaidAfter(String year) {
    return 'Du hast gesagt: nach $year';
  }

  @override
  String get beforeAfterStart => 'Hier begann die Kette';

  @override
  String get beforeAfterPerfect => 'Kein einziger daneben.';

  @override
  String biggerPairsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Paare heute',
      one: '1 Paar heute',
    );
    return '$_temp0';
  }

  @override
  String get sixtySkill => 'Intuition';

  @override
  String get spotSkill => 'Scharfblick';

  @override
  String get tfSkill => 'Urteilskraft';

  @override
  String get biggerSkill => 'Proportion';

  @override
  String get closerSkill => 'Schätzung';

  @override
  String get magnitudeSkill => 'Maßstab';

  @override
  String get rangeSkill => 'Kalibrierung';

  @override
  String get stakeSkill => 'Überzeugung';

  @override
  String get numberSkill => 'Präzision';

  @override
  String get inOrderSkill => 'Chronologie';

  @override
  String get whatYearSkill => 'Datierung';

  @override
  String get beforeAfterSkill => 'Abfolge';

  @override
  String get sixtyAsks => 'Acht Behauptungen gegen die Uhr.';

  @override
  String get spotAsks => 'Vier Behauptungen, eine davon falsch.';

  @override
  String get tfAsks => 'Behauptungen, bei denen fast alle irren.';

  @override
  String get biggerAsks => 'Zwei Zahlen. Welche ist größer?';

  @override
  String get closerAsks => 'Schritt für Schritt an eine Zahl heran.';

  @override
  String get magnitudeAsks => 'Die richtige Zehnerpotenz finden.';

  @override
  String get rangeAsks => 'Ein Bereich, gerade breit genug.';

  @override
  String get stakeAsks => 'Punkte setzen, so sicher du bist.';

  @override
  String get numberAsks => 'Leg dich auf eine Zahl fest.';

  @override
  String get inOrderAsks => 'Vier Momente, der früheste zuerst.';

  @override
  String get whatYearAsks => 'Einen Moment seinem Jahr zuordnen.';

  @override
  String get beforeAfterAsks => 'Jeder Moment gegen den vorigen.';

  @override
  String get challengeBest => 'Bestwert';

  @override
  String get challengeToday => 'Heute';

  @override
  String get challengeAccuracy => 'Trefferquote';

  @override
  String get challengeTime => 'Zeit';

  @override
  String challengeSeconds(int s) {
    return '$s s';
  }

  @override
  String get challengePersonalBest => 'Persönlicher Bestwert';

  @override
  String challengeAboveChance(int n, int of) {
    return 'Über dem Zufall: Raten allein ergibt im Schnitt $n von $of.';
  }

  @override
  String challengeAtChance(int n, int of) {
    return 'Gleichauf mit dem Zufall: Raten allein ergibt im Schnitt $n von $of.';
  }

  @override
  String challengeBelowChance(int n, int of) {
    return 'Unter dem Zufall: Raten allein ergibt im Schnitt $n von $of.';
  }

  @override
  String sixtyUnanswered(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Die Zeit lief ab, $n Behauptungen blieben unbeantwortet.',
      one: 'Die Zeit lief ab, eine Behauptung blieb unbeantwortet.',
    );
    return '$_temp0';
  }

  @override
  String get challengeAgain => 'Noch einmal';

  @override
  String get spotRules =>
      'Vier Behauptungen: Drei sind wahr, eine ist falsch. Finde die falsche. Gemessen wird, wie gut du eine fundierte Behauptung von einer unterscheidest, die nur richtig klingt.';

  @override
  String get spotAsk => 'Tippe auf die Behauptung, die du für falsch hältst.';

  @override
  String get biggerRules =>
      'Zwei Zahlen, jede die Antwort auf die Frage einer Karte. Tippe auf die, die du für größer hältst. Gemessen wird dein Sinn für Proportionen.';

  @override
  String get biggerAsk => 'Tippe auf die Karte mit der größeren Antwort.';

  @override
  String biggerRight(String big, String small) {
    return 'Richtig: $big ist mehr als $small.';
  }

  @override
  String biggerWrong(String big, String small) {
    return 'Daneben: $big ist mehr als $small.';
  }

  @override
  String get closerRules =>
      'Taste dich Schritt für Schritt an einen Anteil heran: Sag jedes Mal, ob er über oder unter der Mitte des verbliebenen Bereichs liegt. Gemessen wird dein Schätzvermögen.';

  @override
  String closerDoneSteps(String said, int right, int steps) {
    return 'Es sind $said: $right von $steps Schritten richtig.';
  }

  @override
  String closerExactSteps(String said, int right, int steps) {
    return 'Es sind genau $said: $right von $steps Schritten richtig.';
  }

  @override
  String closerStepsRight(int right, int steps) {
    return '$right von $steps Schritten richtig.';
  }

  @override
  String get magnitudeRules =>
      'Zehn, tausend oder eine Million? Wähle die Zehnerpotenz, die der Antwort am nächsten ist. Gemessen wird dein Sinn für Größenordnungen, der mehr zählt als die genauen Ziffern.';

  @override
  String get rangeRules =>
      'Setz deine Schätzung, dann einen Bereich darum: Je enger er ist, desto mehr bringt er, wenn die Antwort hineinfällt. Gemessen wird deine Kalibrierung: zu wissen, wie viel du weißt.';

  @override
  String rangeOption(int w, int pts) {
    return '±$w · bringt $pts';
  }

  @override
  String rangeIn(String said, int pts) {
    String _temp0 = intl.Intl.pluralLogic(
      pts,
      locale: localeName,
      other: 'Es sind $said: in deinem Bereich, +$pts Punkte.',
      one: 'Es sind $said: in deinem Bereich, +1 Punkt.',
    );
    return '$_temp0';
  }

  @override
  String rangeOut(String said) {
    return 'Es sind $said: außerhalb deines Bereichs.';
  }

  @override
  String stakeRules(int points) {
    return 'Wähle eine Antwort und setz Punkte darauf, von $points am Tag: Liegst du richtig, verdoppelt sich dein Einsatz; sonst ist er weg. Gemessen wird deine Überzeugung: auf das zu setzen, was du weißt, und nur darauf.';
  }

  @override
  String stakeWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Richtig: Du gewinnst $n Punkte.',
      one: 'Richtig: Du gewinnst 1 Punkt.',
    );
    return '$_temp0';
  }

  @override
  String stakeLost(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Daneben: Du verlierst $n Punkte.',
      one: 'Daneben: Du verlierst 1 Punkt.',
    );
    return '$_temp0';
  }

  @override
  String get numberRules =>
      'Stell mit den Tasten eine einzige Zahl ein und leg dich fest. Gemessen wird deine Genauigkeit: wie nah du kommst, wenn du dich auf eine Zahl festlegen musst.';

  @override
  String tfRightIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Richtig: Es ist wahr.',
      'other': 'Richtig: Es ist falsch.',
    });
    return '$_temp0';
  }

  @override
  String tfWrongIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Daneben: Es ist wahr.',
      'other': 'Daneben: Es ist falsch.',
    });
    return '$_temp0';
  }

  @override
  String inOrderTold(int n, int of) {
    return '$n von $of am richtigen Platz.';
  }

  @override
  String get whatYearYours => 'Dein Jahr';

  @override
  String get whatYearExactly => 'Genau das Jahr';

  @override
  String beforeAfterRight(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Richtig: Es war $year, vor $above.',
      'other': 'Richtig: Es war $year, nach $above.',
    });
    return '$_temp0';
  }

  @override
  String beforeAfterWrong(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Daneben: Es war $year, vor $above.',
      'other': 'Daneben: Es war $year, nach $above.',
    });
    return '$_temp0';
  }

  @override
  String get challengeAnswer => 'Antwort';

  @override
  String get challengeYouSaid => 'Du sagtest';

  @override
  String get challengePoints => 'Punkte';

  @override
  String get challengeThisRound => 'Diese Runde';

  @override
  String get challengeLeftToday => 'Heute übrig';

  @override
  String exploreSubjectLevel(String subject, int n) {
    return '$subject, Level $n';
  }

  @override
  String exploreBecauseSaved(String question) {
    return 'Weil du „$question“ behalten hast';
  }

  @override
  String get todaySeeAgain => 'Nochmal ansehen';

  @override
  String get todaySeeAgainHint =>
      'Die Karten von heute noch einmal, groß, ab der ersten';

  @override
  String get yourFiveFromToday => 'Deine fünf von heute';

  @override
  String get dayMomentTitle => 'Tag geschafft.';

  @override
  String get dayMomentLater => 'Später';

  @override
  String get yourDayCard => 'Dein Tag';

  @override
  String get tuneTitle => 'Deinen Mix anpassen';

  @override
  String get tuneEntryLine => 'Wie viel von jedem Fach, und welche Teile davon';

  @override
  String get tuneLearned =>
      'Schon verschoben durch die Karten, die dir gefielen, und die, die du weggeworfen hast. Schieb, um es zu ändern.';

  @override
  String get tuneFresh =>
      'Schieb ein Fach, um mehr oder weniger davon zu sehen.';

  @override
  String get tuneHowMuch => 'Wie viel von jedem';

  @override
  String get tuneInsideLine =>
      'Die Teile, die dir am besten gefielen, stehen vorn. Tipp einen an, um ihn auszulassen, halt ihn gedrückt, um hineinzusehen.';

  @override
  String get tuneSave => 'Speichern';

  @override
  String get tuneHoldHint =>
      'Halte ein Genre, um die kleineren Themen darin zu öffnen';

  @override
  String get shareDayTitle => 'Teile deinen Tag';

  @override
  String get shareDayRead => 'Fünf Karten, gelesen';

  @override
  String get shareDayTurn => 'Fünf Karten am Tag. Du bist dran.';

  @override
  String shareDaySure(int n) {
    return '$n% sicher';
  }

  @override
  String get shareDayHeadline => 'Die fünf von heute';

  @override
  String get shareFormatCover => 'Cover';

  @override
  String get shareFormatList => 'Liste';

  @override
  String get shareFormatStory => 'Story';

  @override
  String crowdGotRight(int n) {
    return '$n% der Leser lagen richtig';
  }

  @override
  String crowdGotWrong(int n) {
    return 'Auch $n% der Leser lagen falsch';
  }

  @override
  String get challengeFriend => 'Fordere jemanden heraus';

  @override
  String get challengeLine => 'Kriegst du die raus?';

  @override
  String pathFree(int n) {
    return '$n gratis';
  }

  @override
  String pathMoreTitle(int n) {
    return 'Noch $n in diesem Kurs.';
  }

  @override
  String get pathMoreLine =>
      'Jeder Kurs ganz, von der leichtesten Karte bis zur schwersten, und jede Woche eine neue Reihe.';

  @override
  String get pathMoreGo => 'Den ganzen Kurs lesen';

  @override
  String get paywallPathsTitle => 'Jeder Kurs, ganz.';

  @override
  String get paywallPathsMark => 'ganz.';

  @override
  String get paywallPathsLine =>
      'Dein erster Kurs ist gratis, ganz. Mit Astute+ jeder.';

  @override
  String get widgetAskTitle =>
      'Die erste Karte von morgen, auf deinem Home-Bildschirm.';

  @override
  String get widgetAskLine =>
      'Jeden Morgen eine neue Karte, ohne die App zu öffnen, und daneben deine Serie.';

  @override
  String get widgetAskStepHold =>
      'Halte eine freie Stelle auf dem Home-Bildschirm gedrückt.';

  @override
  String get widgetAskStepAppleAdd =>
      'Tippe auf „Bearbeiten“ und dann auf „Widget hinzufügen“.';

  @override
  String get widgetAskStepApplePick =>
      'Suche Astute, wähle eine Größe und tippe auf „Widget hinzufügen“.';

  @override
  String get widgetAskStepAndroidAdd => 'Tippe auf „Widgets“.';

  @override
  String get widgetAskStepAndroidPick =>
      'Suche Astute, halte ein Widget gedrückt und zieh es an seinen Platz.';

  @override
  String get widgetAskLockScreen =>
      'Auch auf dem Sperrbildschirm: halte ihn gedrückt und tippe auf „Anpassen“.';

  @override
  String get widgetAskPin => 'Zum Home-Bildschirm hinzufügen';

  @override
  String get widgetAskGotIt => 'Verstanden';

  @override
  String get widgetAskNotNow => 'Nicht jetzt';

  @override
  String pathCardOf(int n, int total) {
    return 'Karte $n von $total';
  }

  @override
  String get pathDoorNext => 'Weiter im Kurs';

  @override
  String get shareSendCard => 'Karte senden';

  @override
  String get shareAsImage => 'Als Bild';

  @override
  String get shareCopyLink => 'Link kopieren';

  @override
  String get shareTargetMessages => 'Nachrichten';

  @override
  String get shareCopied => 'Kopiert';

  @override
  String get shareAnswerNote =>
      'Deine Freundin oder dein Freund sieht zuerst die Frage. Die Antwort ist einen Tipp entfernt, auf der Seite der Karte.';

  @override
  String get shareWhichSide => 'Auf welcher Seite stehst du?';

  @override
  String get rereadRight => 'Beim ersten Mal hattest du es richtig.';

  @override
  String get rereadWrong => 'Beim ersten Mal lagst du daneben.';

  @override
  String betsDayShareLine(int off) {
    String _temp0 = intl.Intl.pluralLogic(
      off,
      locale: localeName,
      other: '$off Punkte daneben',
      one: '1 Punkt daneben',
      zero: 'genau getroffen',
    );
    return 'Die Wette des Tages bei Astute: $_temp0. Schaffst du es besser?';
  }

  @override
  String get playTheCard => 'Karte spielen';

  @override
  String get openTheCard => 'Karte öffnen';

  @override
  String get perkPathsTitle => 'Jeder Kurs, ganz';

  @override
  String get perkPathsLine =>
      'Dein erster Kurs ist gratis, ganz. Mit Astute+ jeder.';

  @override
  String get journeyStrongest => 'Am stärksten';

  @override
  String get journeyMostMissed => 'Am häufigsten falsch';

  @override
  String journeyRightShare(String pct) {
    return '$pct richtig';
  }

  @override
  String get journeyChangedMind => 'Meinung geändert';

  @override
  String get journeyNewToYou => 'Neu für dich';

  @override
  String journeyReactedOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'von $n Karten, die gefragt haben',
      one: 'von 1 Karte, die gefragt hat',
    );
    return '$_temp0';
  }

  @override
  String journeyKnewAlready(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wusstest du schon',
      one: '1 wusstest du schon',
    );
    return '$_temp0';
  }

  @override
  String get storyLabTitle => 'Deine Reise, als Geschichte';

  @override
  String get storyLabNote => 'Neue Version · im Test, nur TestFlight';

  @override
  String get storyChapterWeek => 'Diese Woche';

  @override
  String get storyChapterWhere => 'Wo du stehst';

  @override
  String get storyChapterReason => 'Wie du denkst';

  @override
  String get storyChapterPractice => 'Üben';

  @override
  String get storyChapterStory => 'Deine Geschichte';

  @override
  String get journeyChapterKnow => 'Was du weißt';

  @override
  String get journeyChapterHabits => 'Deine Gewohnheiten';

  @override
  String get journeyChapterCoach => 'Eine Notiz über dich';

  @override
  String get coachTeaser =>
      'Wie du diese Woche denkst, von der KI aufgeschrieben, wenn du es willst: was gut lief, welche Falle droht, was du als Nächstes probierst.';

  @override
  String get coachRead => 'Die Notiz dieser Woche lesen';

  @override
  String storyHeadlineSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Bei den Antworten, bei denen du sicher warst, lagst du $n von 10 Mal richtig.',
      one: 'Bei den Antworten, bei denen du sicher warst, lagst du 1 von 10 Mal richtig.',
    );
    return '$_temp0';
  }

  @override
  String get storyBetter => 'Besser als letzte Woche.';

  @override
  String get storyWorse => 'Etwas weniger als letzte Woche.';

  @override
  String storyHeadlineStreak(int n) {
    return '$n Tage in Folge. Bleib dran.';
  }

  @override
  String storyHeadlineStrong(String subject, String pct) {
    return 'In $subject liegst du in $pct der Fälle richtig.';
  }

  @override
  String storyHeadlineRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten gelesen. Hier beginnt die Reise.',
      one: 'Eine Karte gelesen. Hier beginnt die Reise.',
      zero: 'Deine erste Karte wartet.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadWeek(int n, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten gelesen',
      one: 'Eine Karte gelesen',
    );
    String _temp1 = intl.Intl.pluralLogic(
      week,
      locale: localeName,
      other: '$week diese Woche.',
      one: 'eine diese Woche.',
      zero: 'diese Woche noch keine.',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String storyHeadlineReadAllWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten gelesen, alle diese Woche.',
      one: 'Bisher eine Karte gelesen.',
    );
    return '$_temp0';
  }

  @override
  String storySaidRight(String sure, String right) {
    return 'Deine Sicherheit: $sure. Du liegst in $right der Fälle richtig.';
  }

  @override
  String storySaidRightToGo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Antworten mit „wie sicher“, dann wird es gemessen.',
      one: 'Noch eine Antwort mit „wie sicher“, dann wird es gemessen.',
    );
    return '$_temp0';
  }

  @override
  String storyOverconfident(String subject, int points) {
    return 'Wo du dir zu sehr vertraust: $subject, um $points Punkte.';
  }

  @override
  String get storyUnlock => 'Mit Astute+ ansehen';

  @override
  String storyPracticeMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Die $n, bei denen du sicher warst und falsch lagst',
      one: 'Die eine, bei der du sicher warst und falsch lagst',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeChanged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Die $n, die deine Meinung geändert haben',
      one: 'Die Karte, die deine Meinung geändert hat',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeBlind(String subject) {
    return '5 neue Karten in $subject';
  }

  @override
  String get storyPracticeNone =>
      'Noch nichts zu üben: Beantworte ein paar Karten, dann kommt es.';

  @override
  String get storyFirstCard => 'Erste Karte';

  @override
  String storyReached(String level) {
    return 'Erreicht: $level';
  }

  @override
  String storyBestStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Beste Serie: $n Tage',
      one: 'Beste Serie: 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String storyCardsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten gelesen',
      one: '1 Karte gelesen',
    );
    return '$_temp0';
  }

  @override
  String get storyToday => 'Heute';

  @override
  String get storySeePath => 'Weg ansehen';

  @override
  String exploreFreshCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n neue Karten oben',
      one: '1 neue Karte oben',
    );
    return '$_temp0';
  }

  @override
  String get exploreUpToDate =>
      'Du bist auf dem neuesten Stand: gerade nichts Neues.';

  @override
  String get deeperTitle => 'Tiefer gehen';

  @override
  String get deeperSimple => 'Einfach erklärt';

  @override
  String get deeperWhy => 'Warum es zählt';

  @override
  String get deeperSides => 'Beide Seiten';

  @override
  String get deeperExample => 'Ein Beispiel aus dem Alltag';

  @override
  String get deeperQuiz => 'Teste mich an einem neuen Fall';

  @override
  String get deeperQuizRight => 'Richtig.';

  @override
  String get deeperQuizWrong => 'Nicht ganz.';

  @override
  String get mathsDailySolve => 'Lös es';

  @override
  String get mathsDailySolved => 'Gelöst';

  @override
  String get mathsDailyMissed => 'Diesmal nicht';

  @override
  String get mathsDailyTomorrow => 'Morgen ein neues';

  @override
  String get mathsDailyAnother => 'Noch eine wie diese';

  @override
  String goalShelf(String goal) {
    return 'Hilft dir bei: $goal';
  }

  @override
  String get goalDecide => 'Entscheidungen im Alltag';

  @override
  String get goalPeople => 'Menschen';

  @override
  String get goalBusiness => 'Arbeit und Business';

  @override
  String get goalMoney => 'Geld und Einkaufen';

  @override
  String get goalHealth => 'Gesundheit';

  @override
  String get goalDecideLine =>
      'Entscheidungen, Risiken und Wahrscheinlichkeiten, ohne Bauchgefühl.';

  @override
  String get goalNews => 'Nachrichten und Social Media';

  @override
  String get goalNewsLine =>
      'Schlagzeilen, Statistiken und Posts: was standhält.';

  @override
  String get goalPeopleLine =>
      'Wer dich überzeugen will, und wie du verstanden wirst.';

  @override
  String get goalBusinessLine =>
      'Verhandlungen, Anreize und die Zahlen hinter einer Idee.';

  @override
  String get goalMoneyLine =>
      'Preise, Angebote, Zinsen: die Fallen eines Deals.';

  @override
  String get goalHealthLine =>
      'Diäten, Heilmittel und Studien: was die Belege sagen.';

  @override
  String mathsDailyStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get deeperYourTake => 'Deine Sicht, geprüft';

  @override
  String get deeperYourTakeHint => 'Schreib, was du darüber denkst…';

  @override
  String get deeperAnalyse => 'Prüfen';

  @override
  String get deeperAsk => 'Frag zu dieser Karte';

  @override
  String get deeperAskHint => 'Deine Frage…';

  @override
  String get deeperSend => 'Fragen';

  @override
  String get deeperSource => 'Quelle';

  @override
  String get deeperOpenSource => 'Original öffnen';

  @override
  String get deeperAiNote => 'Antwortet eine KI: Sie kann sich irren.';

  @override
  String get deeperBusy => 'Ich denke nach…';

  @override
  String get deeperTomorrow => 'Genug für heute: morgen mehr.';

  @override
  String get deeperTryAgain =>
      'Das kam nicht an. Versuch es gleich noch einmal.';

  @override
  String get deeperUnavailable =>
      'Gerade nicht verfügbar. Versuch es später noch einmal.';

  @override
  String get deeperPaused =>
      'Die Antworten pausieren für heute. Morgen sind sie wieder da.';

  @override
  String newsOutlets(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Medien',
      one: '1 Medium',
    );
    return '$_temp0';
  }

  @override
  String newsHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Vor $n Std.',
      zero: 'Gerade eben',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Vor $n Tagen',
      one: 'Gestern',
    );
    return '$_temp0';
  }

  @override
  String get newsWorld => 'Welt';

  @override
  String get newsKeyPoints => 'Das Wichtigste';

  @override
  String get newsBehind => 'Hinter der Nachricht';

  @override
  String get newsMeansForYou => 'Was es für dich bedeutet';

  @override
  String get newsMeans => 'Was es bedeutet';

  @override
  String get newsHappenedBefore => 'Das gab es schon einmal';

  @override
  String get newsSources => 'Quellen';

  @override
  String get newsMadeFrom =>
      'Von Astute aus diesen Berichten geschrieben und an ihnen geprüft.';

  @override
  String get newsWhyItMatters => 'Warum es zählt';

  @override
  String get deeperDeclined => 'Darauf kann sie nicht antworten.';

  @override
  String get deeperPlusOnly => 'Mit Astute+';

  @override
  String get deeperSimpleLead =>
      'Die Idee der Karte, so erzählt wie einem neugierigen Zehnjährigen.';

  @override
  String get deeperSidesLead =>
      'Die stärksten Argumente beider Seiten, und was die Frage entscheiden würde.';

  @override
  String get deeperExampleLead =>
      'Ein Moment aus einem ganz normalen Tag, in dem diese Idee auftaucht.';

  @override
  String get deeperQuizLead =>
      'Ein Fall, den die Karte nicht nennt: eine Frage, drei Antworten.';

  @override
  String get deeperYourTakeLead =>
      'Was an deinem Gedankengang trägt, wo er hakt, und eine Frage, die ihn prüft.';

  @override
  String get deeperAskLead => 'Alles, was die Karte bei dir offengelassen hat.';

  @override
  String get deeperSideA => 'Die eine Seite';

  @override
  String get deeperSideB => 'Die andere Seite';

  @override
  String get deeperVersus => 'VS';

  @override
  String get deeperRetry => 'Erneut versuchen';

  @override
  String get deeperSimpleGo => 'Erklär es mir';

  @override
  String get deeperSidesGo => 'Zeig mir beide Seiten';

  @override
  String get deeperExampleGo => 'Gib mir ein Beispiel';

  @override
  String get deeperQuizGo => 'Teste mich';

  @override
  String get bookOfTheWeek => 'Buch der Woche';

  @override
  String bookIdeas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Ideen',
      one: '1 Idee',
    );
    return '$_temp0';
  }

  @override
  String bookMoreTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Ideen aus diesem Buch',
      one: 'Noch eine Idee aus diesem Buch',
    );
    return '$_temp0';
  }

  @override
  String get bookMoreLine =>
      'Das ganze Buch mit Astute+, und jede Woche neue Bücher gratis.';

  @override
  String get bookMoreGo => 'Das ganze Buch lesen';

  @override
  String bookMinutes(int n) {
    return '$n Min.';
  }

  @override
  String get bookStart => 'Lesen beginnen';

  @override
  String get bookContinue => 'Weiterlesen';

  @override
  String get bookAgain => 'Noch einmal lesen';

  @override
  String get bookTheIdeas => 'Die Ideen';

  @override
  String get bookRecommendedBy => 'Empfohlen von';

  @override
  String get bookFreeThisWeek => 'Diese Woche gratis';

  @override
  String get booksSeeAll => 'Alle ansehen';

  @override
  String get booksLibraryTitle => 'Alle Bücher';

  @override
  String get bookDoneTitle => 'Buch beendet';

  @override
  String bookDoneLine(int ideas, int minutes) {
    return '$ideas große Ideen, in $minutes Minuten.';
  }

  @override
  String bookDoneCount(int count) {
    return 'Gelesene Bücher: $count';
  }

  @override
  String get bookDoneNext => 'Nächstes Buch';

  @override
  String get bookDoneGo => 'Öffnen';

  @override
  String bookRetold(String title, String author) {
    return 'Die Ideen aus $title von $author, in Astutes eigenen Worten erzählt. Das ganze Buch findest du im Buchhandel.';
  }

  @override
  String get foundersTitle => 'Was Gründer lesen';

  @override
  String founderBookCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Bücher',
      one: '1 Buch',
    );
    return '$_temp0';
  }

  @override
  String get founderTheirBooks => 'Empfohlene Bücher';

  @override
  String founderRole(String id, String role) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'bill_gates': 'Mitgründer von Microsoft',
      'warren_buffett': 'Der Investor, der Berkshire Hathaway groß gemacht hat',
      'mark_zuckerberg': 'Gründer von Facebook',
      'charlie_munger': 'Warren Buffetts Partner bei Berkshire Hathaway',
      'marc_andreessen': 'Mitgründer von Netscape und Andreessen Horowitz',
      'tobi_lutke': 'Gründer von Shopify',
      'naval_ravikant': 'Mitgründer von AngelList',
      'other': '$role',
    });
    return '$_temp0';
  }

  @override
  String founderWhere(String id, String where) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'gates_summer': 'GatesNotes, seine Bücher für den Sommer',
      'berkshire_meeting': 'Hauptversammlung von Berkshire Hathaway',
      'berkshire_letter': 'sein Brief an die Aktionäre von Berkshire Hathaway',
      'year_of_books': 'A Year of Books, auf Facebook',
      'publisher_praise': 'sein Lob für das Buch, beim Verlag',
      'ferriss_five': 'The Tim Ferriss Show, unter den fünf besten Büchern, die er gelesen hat',
      'other': '$where',
    });
    return '$_temp0';
  }

  @override
  String founderAbout(String name) {
    return 'Bücher, die $name öffentlich empfohlen hat, mit den zitierten Worten und der Stelle, an der sie fielen. $name steht in keiner Verbindung zu Astute.';
  }

  @override
  String founderPhoto(String author, String licence) {
    return 'Foto: $author, $licence, Wikimedia Commons, zugeschnitten';
  }

  @override
  String founderAlso(String names) {
    return 'Auch empfohlen von $names';
  }

  @override
  String get firstCardTitle => 'Deine erste Karte';

  @override
  String get firstCardSwipeOn => 'Zum Weitergehen wischen';

  @override
  String get trialOfferTitle => 'Teste das ganze Astute+.';

  @override
  String get trialOfferMark => 'Astute+.';

  @override
  String get trialOfferLine =>
      'Die fünf Karten von heute warten so oder so auf dich.';

  @override
  String get trialStepToday => 'Heute';

  @override
  String get trialStepTodayLine =>
      'Ganz Astute+ steht dir offen. Du zahlst nichts.';

  @override
  String trialStepDay(int day) {
    return 'Tag $day';
  }

  @override
  String trialStepReminderLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Wir schicken dir eine Mitteilung: noch $days Tage.',
      one: 'Wir schicken dir eine Mitteilung: noch 1 Tag.',
    );
    return '$_temp0';
  }

  @override
  String get trialStepChargeLine =>
      'Verlängert sich jedes Jahr. Kündige mindestens 24 Stunden vorher, und es kostet nichts.';

  @override
  String get trialOfferStart => 'Testphase starten';

  @override
  String get trialOfferFree => 'Kostenlos weiter';

  @override
  String get paywallStepFree => 'Alles gratis';

  @override
  String get paywallStepRemind => 'Wir erinnern dich';

  @override
  String get paywallChargedToday => 'Abbuchung heute · Jederzeit kündbar';

  @override
  String paywallGoalTitle(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'Für alle, die besser entscheiden wollen.',
      'money': 'Für alle, die sich beim Geld nicht reinlegen lassen.',
      'people': 'Für alle, die Menschen verstehen wollen.',
      'news': 'Für alle, die auf keine Schlagzeile hereinfallen.',
      'health': 'Für alle, die bei Gesundheit Belege wollen.',
      'business': 'Für alle, die bei der Arbeit klar sehen wollen.',
      'other': 'Für alle, die klar sehen wollen.',
    });
    return '$_temp0';
  }

  @override
  String paywallGoalMark(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'besser',
      'money': 'Geld',
      'people': 'Menschen',
      'news': 'Schlagzeile',
      'health': 'Belege',
      'business': 'klar',
      'other': 'klar',
    });
    return '$_temp0';
  }

  @override
  String paywallMadeLine(String subjects) {
    return 'Fünf Karten am Tag aus $subjects, auf deinem Niveau. Was du falsch hast, kommt wieder, bis es sitzt. Und du siehst dich verändern, Woche für Woche.';
  }

  @override
  String subjectsTwo(String a, String b) {
    return '$a und $b';
  }

  @override
  String subjectsThree(String a, String b, String c) {
    return '$a, $b und $c';
  }

  @override
  String get firstWeekTitle => 'Deine erste Woche';

  @override
  String get firstMonthTitle => 'Dein erster Monat';

  @override
  String firstOfferDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage gelesen',
      one: 'Ein Tag gelesen',
    );
    return '$_temp0';
  }

  @override
  String get firstWeekBest => 'Die beste Karte der Woche';

  @override
  String get firstMonthBest => 'Die beste Karte des Monats';

  @override
  String firstOfferBestWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'said': 'Du hast jemandem davon erzählt.',
      'liked': 'Sie hat dir gefallen.',
      'saved': 'Du hast sie gespeichert.',
      'changed': 'Sie hat deine Meinung geändert.',
      'right': 'Du lagst richtig.',
      'other': 'Du hast sie behalten.',
    });
    return '$_temp0';
  }

  @override
  String firstOfferTrialTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+, $days Tage kostenlos',
      one: 'Astute+, einen Tag kostenlos',
    );
    return '$_temp0';
  }

  @override
  String get firstOfferPlusLine =>
      'Jeden Tag alle fünf Karten für dich ausgesucht, jeder Kurs und Bücher in 15 Minuten.';

  @override
  String get firstOfferNotNow => 'Nicht jetzt';

  @override
  String get listenEntry => 'Hör dir die fünf von heute an';

  @override
  String get listenEntryShort => 'Anhören';

  @override
  String get listenTitle => 'Die fünf von heute';

  @override
  String get listenQuestion => 'Frage';

  @override
  String get listenThink => 'Denk kurz nach…';

  @override
  String get listenAnswer => 'Antwort';

  @override
  String get listenPreparing => 'Die Stimme wird vorbereitet…';

  @override
  String get listenWaiting => 'Die nächste Karte ist unterwegs…';

  @override
  String get listenFreeNote =>
      'Die erste Karte ist gratis, die übrigen gibt es mit Astute+.';

  @override
  String get listenOfferTitle => 'Die übrigen Karten von heute, vorgelesen';

  @override
  String get listenOfferLine =>
      'Mit Astute+ hörst du jeden Tag alle fünf, auch bei gesperrtem Bildschirm.';

  @override
  String get listenNothing => 'Auf dieser Karte gibt es nichts zu hören';

  @override
  String get listenCardUnavailable => 'Gerade nicht verfügbar';

  @override
  String get listenUnavailable =>
      'Vorlesen ist gerade nicht verfügbar. Versuch es später noch einmal.';

  @override
  String get listenTomorrow =>
      'Für heute ist das Vorlesen vorbei: morgen mehr.';

  @override
  String get listenDone => 'Alle Karten von heute gehört.';

  @override
  String get listenAgain => 'Noch einmal anhören';

  @override
  String get listenNextCard => 'Nächste Karte';

  @override
  String summaryReadIn(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'In $minutes Minuten lesen',
      one: 'In 1 Minute lesen',
    );
    return '$_temp0';
  }

  @override
  String get summaryContinue => 'Weiterlesen';

  @override
  String get summaryAgain => 'Noch einmal lesen';

  @override
  String summaryPartOf(int part, int of) {
    return 'Teil $part von $of';
  }

  @override
  String summaryMinutesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'noch $n Min.',
      one: 'noch 1 Min.',
    );
    return '$_temp0';
  }

  @override
  String summaryListenFor(int minutes) {
    return 'Anhören · $minutes Min.';
  }

  @override
  String get summaryPause => 'Pause';

  @override
  String get summaryResume => 'Weiter anhören';

  @override
  String get summaryFreeNote =>
      'Der erste Teil ist kostenlos, der Rest gehört zu Astute+.';

  @override
  String get summaryTitle => 'Die Zusammenfassung';

  @override
  String get summaryNowPlaying => 'Läuft gerade';

  @override
  String get summaryNextPart => 'Nächster Teil';

  @override
  String get summaryFinish => 'Abschließen';

  @override
  String get summaryContents => 'Inhalt';

  @override
  String summaryDoneTitle(String title) {
    return 'Du hast $title gelesen';
  }

  @override
  String get summaryDoneLine =>
      'Die Karten des Buchs helfen, dass seine Ideen bleiben.';

  @override
  String get summaryToCards => 'Die Ideen als Karten';

  @override
  String get summaryBackToBook => 'Zurück zum Buch';

  @override
  String get summaryGateTitle =>
      'Der Rest dieser Zusammenfassung gehört zu Astute+';

  @override
  String summaryGateLine(int parts) {
    return 'Alle $parts Teile zum Lesen und Hören, für jedes Buch. Die Bücher der Woche sind für alle kostenlos.';
  }

  @override
  String get summaryNeedsNetwork =>
      'Diese Zusammenfassung braucht einmal Internet.';

  @override
  String get bookAudioBack => '15 Sekunden zurück';

  @override
  String get bookAudioWaiting => 'Der nächste Teil kommt gleich…';

  @override
  String get bookAudioDone => 'Bis zum Ende gehört.';

  @override
  String get bookAudioOfferTitle => 'Hör den Rest des Buchs';

  @override
  String get bookAudioOfferLine =>
      'Mit Astute+ wird dir jede Zusammenfassung ganz vorgelesen, auch bei gesperrtem Bildschirm.';

  @override
  String get bookAudioStop => 'Wiedergabe beenden';

  @override
  String get bookAudioOpen => 'Player öffnen';

  @override
  String get inviteSection => 'Freunde';

  @override
  String get inviteRow => 'Freund einladen';

  @override
  String get inviteRowLine => 'Eine Woche Astute+ für euch beide';

  @override
  String get inviteCodeRow => 'Hast du einen Code?';

  @override
  String get inviteCodeAccepted => 'Code angenommen';

  @override
  String get inviteCodeAcceptedLine =>
      'Deine Woche beginnt, wenn du deinen ersten Tag beendest';

  @override
  String get inviteSheetLine =>
      'Schick einem Freund deinen Code. Wenn er seinen ersten Tag beendet, die fünf Karten, bekommt ihr beide eine Woche Astute+.';

  @override
  String get inviteYourCode => 'Dein Code';

  @override
  String get inviteCopy => 'Kopieren';

  @override
  String get inviteSend => 'Einladung senden';

  @override
  String inviteRules(int cap) {
    return 'Gilt für ein neues Konto, das noch nie Astute+ hatte. Du bekommst bis zu $cap Wochen im Jahr.';
  }

  @override
  String inviteWeeksSoFar(int n, int cap) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n von $cap Wochen in diesem Jahr',
      one: '1 von $cap Wochen in diesem Jahr',
    );
    return '$_temp0';
  }

  @override
  String inviteCapped(int cap) {
    return 'Du hast die $cap Wochen dieses Jahres bekommen. Deine Freunde bekommen ihre trotzdem.';
  }

  @override
  String inviteMessage(String code, String link) {
    return 'Komm zu Astute: fünf Karten am Tag, die den Kopf wach halten. Mit meinem Code $code bekommen wir beide eine Woche Astute+, sobald du deinen ersten Tag beendet hast.\n$link';
  }

  @override
  String inviteMessageCapped(String code, String link) {
    return 'Komm zu Astute: fünf Karten am Tag, die den Kopf wach halten. Mit meinem Code $code bekommst du eine Woche Astute+, sobald du deinen ersten Tag beendet hast.\n$link';
  }

  @override
  String get inviteCodeTitle => 'Der Code eines Freundes';

  @override
  String get inviteCodeLine =>
      'Gib den Code ein, den dir ein Freund geschickt hat. Wenn du deinen ersten Tag beendest, bekommt ihr beide eine Woche Astute+.';

  @override
  String get inviteCodeUse => 'Code verwenden';

  @override
  String get inviteCodeWaitingLine =>
      'Beende deinen ersten Tag, die fünf Karten: Dann beginnt die Woche Astute+, für dich und für den Freund, der dich eingeladen hat.';

  @override
  String get inviteRefusedUnknown =>
      'Diesen Code gibt es nicht. Prüf die Zeichen und versuch es noch einmal.';

  @override
  String get inviteRefusedOwn =>
      'Das ist dein eigener Code: Schick ihn einem Freund.';

  @override
  String get inviteRefusedUsed =>
      'Du hast schon den Code eines Freundes verwendet.';

  @override
  String get inviteRefusedLate =>
      'Codes gelten für neue Konten, in ihrer ersten Woche.';

  @override
  String get inviteRefusedPlus =>
      'Codes gelten für Konten, die noch nie Astute+ hatten.';

  @override
  String get inviteSuccessTitle => 'Eine Woche Astute+, geschenkt.';

  @override
  String get inviteSuccessPlan => 'Astute+ · eine Woche';

  @override
  String inviteSuccessUntil(String date) {
    return 'Bis zum $date';
  }

  @override
  String get inviteSuccessFoot =>
      'Nichts zu bezahlen und nichts zu kündigen: Danach bist du wieder im Gratis-Tarif.';

  @override
  String inviteEarned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n Freunde haben ihren ersten Tag beendet: $n Wochen Astute+ für dich.',
      one: 'Ein Freund hat seinen ersten Tag beendet: eine Woche Astute+ für dich.',
    );
    return '$_temp0';
  }

  @override
  String get firstDayTitle => 'Dein erster Tag ist geschafft';

  @override
  String firstDayRight(int right, int total) {
    return 'Du hattest $right von $total richtig.';
  }

  @override
  String get firstDayRemind => 'Erinnere mich morgen';

  @override
  String firstDayReminded(String time) {
    return 'Wir erinnern dich morgen um $time.';
  }

  @override
  String firstDaySureEven(int sure, int right, int total) {
    return 'Du warst dir zu $sure % sicher und hattest $right von $total richtig: fast deckungsgleich.';
  }

  @override
  String firstDaySureUnder(int sure, int right, int total) {
    return 'Du warst dir zu $sure % sicher und hattest $right von $total richtig: Du weißt mehr, als du denkst.';
  }

  @override
  String firstDaySureOver(int sure, int right, int total) {
    return 'Du warst dir zu $sure % sicher und hattest $right von $total richtig. In ein paar Tagen siehst du, was dein „sicher“ wert ist.';
  }

  @override
  String get firstDayOpensTomorrow => 'morgen';

  @override
  String get firstDaySeeYou => 'Bis morgen';

  @override
  String get earlyReadingTag => 'Erste Einschätzung';

  @override
  String earlyReadingAll(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal $level % gesagt und lagst jedes Mal richtig',
      two: 'zweimal $level % gesagt und lagst beide Male richtig',
      one: 'einmal $level % gesagt und lagst richtig',
    );
    return 'Bisher: Du hast $_temp0.';
  }

  @override
  String earlyReadingNone(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal $level % gesagt und lagst jedes Mal falsch',
      two: 'zweimal $level % gesagt und lagst beide Male falsch',
      one: 'einmal $level % gesagt und lagst falsch',
    );
    return 'Bisher: Du hast $_temp0.';
  }

  @override
  String earlyReadingSome(int level, int n, int right) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n-mal',
      two: 'zweimal',
    );
    String _temp1 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right-mal',
      two: 'zweimal',
      one: 'einmal',
    );
    return 'Bisher: Du hast $_temp0 $level % gesagt und lagst $_temp1 richtig.';
  }

  @override
  String get journeyClearEyebrow => 'Diese Woche frei sichtbar';

  @override
  String journeyClearBlind(String subject) {
    return 'Dein blinder Fleck: $subject';
  }

  @override
  String journeyClearStrong(String subject) {
    return 'Deine Stärke: $subject';
  }

  @override
  String journeyClearShare(String pct, int n) {
    return '$pct richtig, bei deinen letzten $n Antworten in diesem Fach.';
  }

  @override
  String journeyClearMemoryDays(int days, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days Tagen',
      two: 'zwei Tagen',
      one: 'einem Tag',
    );
    return 'Nach $_temp0 weißt du noch $right von $of.';
  }

  @override
  String journeyClearMemoryWeeks(int weeks, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks Wochen',
      one: 'einer Woche',
    );
    return 'Nach $_temp0 weißt du noch $right von $of.';
  }

  @override
  String get journeyClearBlindNotYet =>
      'Sechs Antworten in zwei Fächern, dann steht hier das, in dem du am häufigsten danebenliegst.';

  @override
  String get journeyClearStrongNotYet =>
      'Sechs Antworten in einem Fach, dann steht hier das, in dem du am stärksten bist.';

  @override
  String journeyClearSureNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Noch $n Antworten mit „wie sicher“, dann steht hier eine erste Einschätzung.',
      one: 'Noch eine Antwort mit „wie sicher“, dann steht hier eine erste Einschätzung.',
    );
    return '$_temp0';
  }

  @override
  String get journeyClearMemoryNotYet =>
      'Karten kommen nach 2, 7 und 21 Tagen zurück: Hier siehst du, wie viele du noch weißt.';

  @override
  String get journeyPreviewDoor =>
      'Jede Woche eine andere Zahl. Astute+ öffnet den Rest.';

  @override
  String weekSheetOf(String date) {
    return 'Die Woche vom $date';
  }

  @override
  String weekSheetRightValue(int right, int n) {
    return '$right von $n';
  }

  @override
  String get weekSheetRightLabel => 'Richtige Antworten';

  @override
  String weekSheetAcross(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'bei $n Antworten',
      one: 'bei 1 Antwort',
    );
    return '$_temp0';
  }

  @override
  String get weekSheetOverLabel => 'Wo du dir zu sehr vertraust';

  @override
  String get weekSheetMemoryLabel => 'Was du noch weißt';

  @override
  String get weekSheetAccount => 'Behalte deine Woche auf jedem Handy';

  @override
  String giftTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ gehört dir für $days Tage.',
      one: 'Astute+ gehört dir für einen Tag.',
    );
    return '$_temp0';
  }

  @override
  String get giftMark => 'gehört dir';

  @override
  String get giftLine => 'Ohne Kreditkarte, ohne Kündigung.';

  @override
  String get giftStepEndLine =>
      'Wieder der Gratis-Tarif. Es wird nichts abgebucht.';

  @override
  String get giftStart => 'Loslegen';

  @override
  String giftEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ gehört dir noch $days Tage.',
      one: 'Letzter Tag mit Astute+.',
    );
    return '$_temp0';
  }

  @override
  String giftPlanUntil(String date) {
    return 'Astute+ · geschenkt bis $date';
  }

  @override
  String get giftEndEyebrow => 'Dein Geschenk ist vorbei';

  @override
  String giftEndTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Deine $days Tage mit Astute+.',
      one: 'Dein Tag mit Astute+.',
    );
    return '$_temp0';
  }

  @override
  String get giftEndDaysLabel => 'Tage gelesen';

  @override
  String giftEndBackRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'erst falsch, dann richtig',
      one: 'erst falsch, dann richtig',
    );
    return '$_temp0';
  }

  @override
  String get giftLossTitle => 'Ab heute, im Gratis-Tarif';

  @override
  String giftLossRandom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n deiner fünf Karten kommen zufällig.',
      one: 'Eine deiner fünf Karten kommt zufällig.',
    );
    return '$_temp0';
  }

  @override
  String get giftLossMisses =>
      'Was du falsch hast, kommt nicht mehr unter deinen fünf zurück: Es wartet in Entdecken.';

  @override
  String get giftLossAsk => 'Der Assistent zu jeder Karte bleibt bei Astute+.';

  @override
  String get giftKeep => 'Astute+ behalten';

  @override
  String sixthRandomToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Heute kamen $n deiner fünf zufällig.',
      one: 'Heute kam eine deiner fünf zufällig.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTodayPlus =>
      'Mit Astute+ wären alle fünf für dich gewählt gewesen.';

  @override
  String sixthRandomTomorrow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Morgen kommen $n deiner fünf zufällig.',
      one: 'Morgen kommt eine deiner fünf zufällig.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTomorrowPlus =>
      'Mit Astute+ alle fünf für dich gewählt: aus deinem Mix, auf deinem Niveau.';

  @override
  String sixthSureWrong(String sure) {
    return 'Heute lagst du bei einer falsch, bei der du dir zu $sure sicher warst.';
  }

  @override
  String get sixthSureWrongPlus =>
      'Mit Astute+ kommt sie unter deinen fünf zurück.';

  @override
  String sixthMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n Karten, die du falsch hattest, sind zurück: Sie warten in Entdecken.',
      one: 'Eine Karte, die du falsch hattest, ist zurück: Sie wartet in Entdecken.',
    );
    return '$_temp0';
  }

  @override
  String get sixthMissesPlus =>
      'Mit Astute+ kommt, was du falsch hast, unter deinen fünf zurück, eine pro Tag.';

  @override
  String sixthLevel(String subject, int right, int of) {
    return 'In $subject liegst du $right-mal von $of richtig.';
  }

  @override
  String sixthLevelPlus(String subject) {
    return 'Mit Astute+ kämen deine Karten in $subject ein Level höher.';
  }

  @override
  String get paywallScience =>
      'Kalibrierung lässt sich messen und mit Rückmeldung trainieren. Astute misst deine.';

  @override
  String get paywallScienceSource => 'Prognoseforschung: Tetlock, Mellers';

  @override
  String get paywallWarnBefore =>
      'Wir erinnern dich zwei Tage vor der Abbuchung';

  @override
  String get plusInTheAppAndroid =>
      'Astute+ gibt es in der App: Lade Astute auf Android und starte deine kostenlose Testphase. Fürs iPhone kommt die App bald.';

  @override
  String get exploreCapTitle => 'Für heute endet Entdecken hier.';

  @override
  String exploreCapLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Du hast $n Karten über deine fünf hinaus gelesen. Morgen kommen neue.',
      one: 'Du hast eine Karte über deine fünf hinaus gelesen. Morgen kommen neue.',
    );
    return '$_temp0';
  }

  @override
  String get exploreCapPlus => 'Mit Astute+ hat Entdecken kein Ende.';

  @override
  String todayLineSure(int right, int asked, int sure) {
    return 'Gestern $right von $asked, und du warst dir zu $sure % sicher.';
  }

  @override
  String todayLineRight(int right, int asked) {
    return 'Gestern $right von $asked.';
  }

  @override
  String get todayLineRead => 'Gestern hast du alle fünf gelesen.';

  @override
  String todayLineFirstSubject(String subject) {
    return 'Heute deine erste Karte in $subject.';
  }

  @override
  String freezeSavedLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Du hast $days Tage ausgesetzt: Deine Serie ist sicher.',
      one: 'Gestern hast du ausgesetzt: Deine Serie ist sicher.',
    );
    return '$_temp0';
  }

  @override
  String freezeCoversLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Fällt ein Tag aus, hält die Serie: Du hast $n Joker.',
      one: 'Fällt ein Tag aus, hält die Serie: Du hast 1 Joker.',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentEyebrow => 'Am Stück';

  @override
  String streakMomentUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tage',
      one: 'Tag',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentWeek =>
      'Eine ganze Woche. Morgen ist eine Karte mehr der fünf für dich ausgewählt.';

  @override
  String streakMomentNext(int next) {
    return 'Morgen werden es $next.';
  }

  @override
  String get deeperWatchMore => 'Mehr im Video';

  @override
  String get introTopicsTitle => 'Zwanzig Fächer';

  @override
  String get introMixTitle => 'Du wählst den Mix';

  @override
  String get introMixLine =>
      'Dreh ein Fach runter, um weniger davon zu sehen, oder ganz aus.';

  @override
  String get introThirtyTitle => 'Zwei Minuten am Tag';

  @override
  String get introThirtyLine =>
      'Eine Benachrichtigung, fünf Karten und eine Serie, die du nicht reißen lassen willst.';

  @override
  String introNotifyWhen(String time) {
    return 'Morgen, $time';
  }

  @override
  String get introNotifyLine => 'Deine fünf sind bereit.';

  @override
  String get introOneOfFive => '1 VON 5';

  @override
  String get introDayOne => 'TAG 2';

  @override
  String get introTapTomorrow => 'MORGEN TIPPEN UND ERFAHREN';

  @override
  String get introDayOneTomorrow => 'TAG 1 · HEUTE';

  @override
  String get introDaySevenStreak => 'TAG 7 · ERSTE SERIE';

  @override
  String get introRainLine =>
      'Jeden Morgen fünf neue, gezogen aus allen zwanzig.';

  @override
  String get gameStepSixty1 => 'Acht Aussagen, eine Minute';

  @override
  String get gameStepSixty2 => 'Tippe schnell Wahr oder Falsch';

  @override
  String get gameStepSixty3 => 'Halte deine Serie';

  @override
  String get gameStepBigger1 => 'Zwei Karten, zwei Zahlen';

  @override
  String get gameStepBigger2 => 'Tippe auf die größere';

  @override
  String get gameStepBigger3 => 'Lerne die echten Zahlen';

  @override
  String get gameStepRange1 => 'Schätze die Zahl';

  @override
  String get gameStepRange2 => 'Wähle, wie breit dein Bereich ist';

  @override
  String get gameStepRange3 => 'Schmal und richtig bringt am meisten';

  @override
  String get gameStepOrder1 => 'Vier Momente der Geschichte';

  @override
  String get gameStepOrder2 => 'Bring sie in die richtige Reihenfolge';

  @override
  String get gameStepOrder3 => 'Sieh die Jahreszahlen';

  @override
  String get gameVerdictTop => 'Makellos!';

  @override
  String get gameVerdictGood => 'Großartig!';

  @override
  String get gameVerdictOk => 'Gut gemacht';

  @override
  String get gameVerdictLow => 'Weiter so';

  @override
  String get gameNoBest => 'Deine erste Runde';

  @override
  String get personalWhyTitle => 'Warum willst du lernen?';

  @override
  String get personalWhyLine => 'Wähle, was am besten zu dir passt.';

  @override
  String get personalWhyWork => 'Für den Job';

  @override
  String get personalWhyWorkLine => 'Schärfer in dem, was ich tue';

  @override
  String get personalWhyCuriosity => 'Aus Neugier';

  @override
  String get personalWhyCuriosityLine =>
      'Ich will wissen, wie Dinge funktionieren';

  @override
  String get personalWhyImpress => 'Um zu beeindrucken';

  @override
  String get personalWhyImpressLine => 'Etwas Gutes für den Abend';

  @override
  String get personalTimeTitle => 'Wie viel Zeit am Tag?';

  @override
  String get personalTimeLine =>
      'Wenig und regelmäßig schlägt viel und selten.';

  @override
  String personalMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get personalTime2Line => 'So lange wie ein Kaffee';

  @override
  String get personalTime5Line => 'Fünf Karten, in Ruhe';

  @override
  String get personalTime10Line => 'Fünf Karten und das Warum dahinter';

  @override
  String get personalWhenTitle => 'Wann liest du meistens?';

  @override
  String get personalWhenLine =>
      'Dann erinnern wir dich. Du kannst es jederzeit ändern.';

  @override
  String get personalWhenMorning => 'Morgens';

  @override
  String get personalWhenLunch => 'In der Pause';

  @override
  String get personalWhenEvening => 'Abends';

  @override
  String get personalGoalTitle => 'Setz dir ein Ziel';

  @override
  String personalGoalLine(int minutes) {
    return '$minutes Minuten am Tag. Wie viele Tage am Stück?';
  }

  @override
  String get personalGoalUnit => 'Tage am Stück';

  @override
  String get personalGoalPopular => 'Empfohlen';

  @override
  String personalGoalCommit(int days) {
    return 'Ich schaffe $days Tage';
  }

  @override
  String get personalGoalMeaning3 => 'Ein erster Vorgeschmack';

  @override
  String get personalGoalMeaning3Line =>
      'Genug, um zu sehen, ob es zu dir passt.';

  @override
  String get personalGoalMeaning7 => 'Eine ganze Woche';

  @override
  String get personalGoalMeaning7Line => 'Sieben Tage, fünfunddreißig Karten.';

  @override
  String get personalGoalMeaning14 => 'Zwei ganze Wochen';

  @override
  String get personalGoalMeaning14Line => 'Vierzehn Tage, siebzig Karten.';

  @override
  String get personalGoalMeaning30 => 'Ein ganzer Monat';

  @override
  String get personalGoalMeaning30Line =>
      'Dreißig Tage, hundertfünfzig Karten.';

  @override
  String personalGoalCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Dinge, die du weißt',
      one: '1 neue Sache, die du weißt',
    );
    return '$_temp0';
  }

  @override
  String get paywallWhyWorkTitle => 'Im Job\nmacht dir keiner was vor.';

  @override
  String get paywallWhyWorkMark => 'was vor.';

  @override
  String get paywallWhyCuriousTitle => 'Neugierig,\naber nicht naiv.';

  @override
  String get paywallWhyCuriousMark => 'Neugierig,';

  @override
  String get paywallWhyImpressTitle =>
      'Die beste Geschichte.\nUnd sie ist wahr.';

  @override
  String get paywallWhyImpressMark => 'wahr.';

  @override
  String streakGoalKept(int goal) {
    return '$goal am Stück: Ziel erreicht.';
  }

  @override
  String streakGoalToGo(int goal, int left) {
    return 'Dein Ziel: $goal am Stück. Noch $left.';
  }

  @override
  String get moreLikeThis => 'Mehr davon';

  @override
  String moreOfSubject(String subject) {
    return 'Mehr $subject';
  }

  @override
  String lessOfSubject(String subject) {
    return 'Weniger $subject';
  }

  @override
  String get notifPreTitle => 'Deine fünf, pünktlich';

  @override
  String get notifPreLine =>
      'Eine Mitteilung am Tag mit der Frage, die auf dich wartet. Die Uhrzeit änderst du im Profil.';

  @override
  String get notifPreYes => 'Einschalten';

  @override
  String get notifPreNotNow => 'Nicht jetzt';

  @override
  String placePillNear(String place) {
    return 'Nahe $place';
  }

  @override
  String placePillIn(String place) {
    return 'In $place';
  }

  @override
  String get newsAllOfToday => 'Alles von heute';

  @override
  String get newsTodaysNews => 'Nachrichten von heute';

  @override
  String get newsOverview => 'Überblick';

  @override
  String get newsExplainSimply => 'Einfach erklärt';

  @override
  String get newsTwoSides => 'Zwei Seiten';

  @override
  String get newsHowWeGotHere => 'Wie es dazu kam';

  @override
  String get newsListen => 'Anhören';

  @override
  String get newsListenAll => 'Alle anhören';

  @override
  String newsMinutes(int n) {
    return '$n Min.';
  }

  @override
  String newsDeskToday(String desk) {
    return '$desk heute';
  }

  @override
  String newsStories(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Meldungen',
      one: '1 Meldung',
    );
    return '$_temp0';
  }

  @override
  String get newsSeeAll => 'Alle';

  @override
  String get newsLead => 'Aufmacher';

  @override
  String get newsMoreLikeThis => 'Mehr Meldungen wie diese?';

  @override
  String get newsSourcesChecked => 'Jede Aussage daran geprüft';

  @override
  String get profileTipTitle => 'Mach es zu deinem';

  @override
  String get profileTipLine =>
      'Im Profil kannst du deine Fächer ändern, die Fähigkeiten wählen, die du aufbauen willst, und deine Erinnerung verschieben.';

  @override
  String get profileTipOpen => 'Profil öffnen';

  @override
  String get profileTipLater => 'Später';

  @override
  String get profileTipEyebrow => 'Im Profil';

  @override
  String get notifPreNow => 'jetzt';

  @override
  String get profileTipShort => 'All das änderst du jederzeit im Profil.';

  @override
  String get profileTipSubjects => 'Fächer';

  @override
  String get profileTipSkills => 'Fähigkeiten';

  @override
  String get profileTipReminder => 'Erinnerung';

  @override
  String get profileGuideTitle => 'Hier stellst du Astute ein';

  @override
  String get profileGuideLine =>
      'Fächer und Fähigkeiten gleich darunter. Die Erinnerung hinter dem Zahnrad.';

  @override
  String get profileGuideClose => 'Schließen';

  @override
  String get learnTitle => 'Lernen';

  @override
  String get learnLine =>
      'Von zehn Minuten bis zu einer Stunde: wähl nach deiner Zeit.';

  @override
  String get learnMiniTitle => 'Kurse';

  @override
  String get learnMiniLine =>
      'Ein Thema in zehn Karten, von leicht bis schwer.';

  @override
  String get learnMiniDuration => '10 Karten · ~10 Min.';

  @override
  String learnLevel(int n) {
    return 'Level $n';
  }

  @override
  String get learnCoursesTitle => 'Kurse';

  @override
  String get learnCoursesLine =>
      'Lange Lektionen zum Lesen, Hören und Ansehen.';

  @override
  String learnCourseDuration(int n, int minutes) {
    return '$n Lektionen · $minutes Min.';
  }

  @override
  String get learnBooksTitle => 'Bücher';

  @override
  String get learnBooksLine => 'Ein ganzes Buch in etwa 15 Minuten.';

  @override
  String get learnBookDuration => '~15 Min. · lesen oder hören';

  @override
  String get learnContinueCourse => 'Weiter mit dem Kurs';

  @override
  String get learnSeeAll => 'Alle ansehen';

  @override
  String get learnMiniKicker => 'Kurs';

  @override
  String get learnCourseKicker => 'Ein Kurs zu diesem Thema';

  @override
  String coverMiniLabel(int n) {
    return 'Kurs · $n Karten';
  }

  @override
  String get coverCourseLabel => 'Kurs';

  @override
  String signingInWithMethod(String method) {
    return 'Anmeldung mit $method …';
  }

  @override
  String get signInVeilDone => 'Du bist drin';

  @override
  String get signInVeilLine => 'Deine Tage bleiben sicher';

  @override
  String get tfWhy => 'Warum';

  @override
  String get tfRightShort => 'Richtig.';

  @override
  String tfWrongShort(String side) {
    return 'Es ist $side.';
  }

  @override
  String get fiveIntroHead => 'Fünf Fragen. Fünf Fächer. Ein Ergebnis.';

  @override
  String get fiveIntroLine =>
      'Heute für alle dieselben fünf. Antworten, festlegen und sehen, wo du stehst.';

  @override
  String get fiveIntroMinutes => 'Etwa 2 Min.';

  @override
  String fiveIntroPoints(int max) {
    return '$max Punkte';
  }

  @override
  String fiveIntroPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bisher $n Spieler',
      one: 'Bisher 1 Spieler',
    );
    return '$_temp0';
  }

  @override
  String fiveIntroStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Tage in Folge',
      one: '1 Tag in Folge',
    );
    return '$_temp0';
  }

  @override
  String get fiveStart => 'Spielen';

  @override
  String fiveResume(int n, int total) {
    return 'Weiter · $n von $total';
  }

  @override
  String fiveVerdict(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      '0': 'Harte fünf heute.',
      '1': 'Eine richtig. Morgen gibt es fünf neue.',
      '2': 'Zwei richtig. Gar nicht schlecht.',
      '3': 'Drei richtig. Solide.',
      '4': 'Vier richtig. Scharf.',
      '5': 'Alle fünf. Makellos.',
      'other': '$right richtig.',
    });
    return '$_temp0';
  }

  @override
  String get fiveReview => 'Ansehen';

  @override
  String get fiveScore => 'Punkte';

  @override
  String paywallFreeFirst(int n) {
    return 'Erste $n';
  }

  @override
  String get xwTitle => 'Das Kreuzworträtsel des Tages';

  @override
  String get xwTile => 'Kreuzworträtsel';

  @override
  String get xwSkill => 'Erinnern';

  @override
  String get xwAsks => 'Die Nachrichten von heute, in einem kleinen Gitter.';

  @override
  String get xwRules =>
      'Ein kleines Kreuzworträtsel, jeden Morgen aus den Nachrichten des Tages gemacht: Jede Lösung ist ein Wort aus einer der Geschichten, jeder Hinweis ein Satz der Geschichte selbst. Es misst, wie viel von dem, was du liest, hängen bleibt.';

  @override
  String get xwHow =>
      'Lösungen haben vier bis acht Buchstaben, ohne Leerzeichen und Umlaute.';

  @override
  String get xwMadeFrom => 'Gemacht aus';

  @override
  String get xwEvergreen =>
      'Heute gibt es wenig Nachrichten, also besteht das Gitter aus Dingen, die wahr bleiben.';

  @override
  String xwWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wörter',
      one: '1 Wort',
    );
    return '$_temp0';
  }

  @override
  String xwStoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Geschichten',
      one: '1 Geschichte',
    );
    return '$_temp0';
  }

  @override
  String get xwAcross => 'Waagerecht';

  @override
  String get xwDown => 'Senkrecht';

  @override
  String xwClueHead(int number, String direction) {
    return '$number $direction';
  }

  @override
  String get xwClues => 'Hinweise';

  @override
  String get xwReveal => 'Aufdecken';

  @override
  String get xwRevealHint =>
      'Einen Buchstaben, ein Wort oder das Gitter aufdecken';

  @override
  String get xwDelete => 'Löschen';

  @override
  String get xwPrev => 'Vorheriger Hinweis';

  @override
  String get xwNext => 'Nächster Hinweis';

  @override
  String get xwCheck => 'Prüfen';

  @override
  String get xwCheckHint => 'Einen Buchstaben, ein Wort oder das Gitter prüfen';

  @override
  String get xwCheckLine =>
      'Falsche Buchstaben werden markiert. Die Lösungen bleiben verborgen.';

  @override
  String get xwRevealLine => 'Jeder aufgedeckte Buchstabe wird gezählt.';

  @override
  String get xwThisLetter => 'Dieser Buchstabe';

  @override
  String get xwThisWord => 'Dieses Wort';

  @override
  String get xwWholeGrid => 'Das ganze Gitter';

  @override
  String xwOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Fast: $count Buchstaben stimmen nicht.',
      one: 'Fast: 1 Buchstabe stimmt nicht.',
    );
    return '$_temp0';
  }

  @override
  String xwCheckOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Buchstaben stimmen nicht.',
      one: '1 Buchstabe stimmt nicht.',
    );
    return '$_temp0';
  }

  @override
  String get xwCheckFine => 'Bisher alles richtig.';

  @override
  String get xwCheckEmpty => 'Noch nichts zu prüfen.';

  @override
  String xwChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count falsche Buchstaben wurden angezeigt.',
      one: '1 falscher Buchstabe wurde angezeigt.',
    );
    return '$_temp0';
  }

  @override
  String get xwMarked => 'als falsch markiert';

  @override
  String xwSolved(String time) {
    return 'Gelöst in $time';
  }

  @override
  String get xwClean => 'Jedes Feld selbst gelöst.';

  @override
  String get xwFromNews => 'Jedes Wort stand in den heutigen Nachrichten.';

  @override
  String xwHelped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gelöst, mit $count aufgedeckten Buchstaben.',
      one: 'Gelöst, mit 1 aufgedeckten Buchstaben.',
    );
    return '$_temp0';
  }

  @override
  String get xwTime => 'Zeit';

  @override
  String get xwShown => 'Aufgedeckt';

  @override
  String get xwWords => 'Wörter';

  @override
  String get xwStories => 'Die Geschichten darin';

  @override
  String xwSquare(int row, int column, String letter) {
    return 'Zeile $row, Spalte $column, $letter';
  }

  @override
  String get xwEmpty => 'leer';

  @override
  String get newsWeek => 'Diese Woche';

  @override
  String get newsWeekTitle => 'Die Woche in Nachrichten';

  @override
  String newsWeekInMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Deine Woche in $n Minuten',
      one: 'Deine Woche in einer Minute',
    );
    return '$_temp0';
  }

  @override
  String newsWeekCount(int stories, int themes) {
    String _temp0 = intl.Intl.pluralLogic(
      stories,
      locale: localeName,
      other: '$stories Meldungen',
      one: '1 Meldung',
    );
    String _temp1 = intl.Intl.pluralLogic(
      themes,
      locale: localeName,
      other: '$themes Themen',
      one: '1 Thema',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String newsWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bisher $n Tage Nachrichten',
      one: 'Bisher 1 Tag Nachrichten',
    );
    return '$_temp0';
  }

  @override
  String get newsWeekListen => 'Briefing anhören';

  @override
  String get newsWeekIntro => 'Deine Woche in den Nachrichten.';

  @override
  String get newsWeekOutro =>
      'Das war deine Woche. Jede Meldung findest du in der App, wann immer du mehr willst.';

  @override
  String get newsWeekEmptyTitle => 'Deine Woche wird noch geschrieben';

  @override
  String get newsWeekEmptyBody =>
      'Jede Morgenausgabe ergänzt sie. Schau in ein, zwei Tagen wieder vorbei – dann gibt es die ganze Woche in wenigen Minuten.';

  @override
  String get newsWeekTop => 'Die wichtigsten Meldungen';

  @override
  String get newsWeekOpen => 'Rückblick lesen';

  @override
  String storyCardKind(int n) {
    return 'Geschichte · $n Bilder';
  }

  @override
  String get storyCardPlay => 'Zum Abspielen tippen';

  @override
  String get todayCoverFull => 'Vollbild';

  @override
  String get todayCoverStory => 'Geschichte';

  @override
  String get todayCoverStart => 'Starten';

  @override
  String get todayCoverPlay => 'Abspielen';

  @override
  String get todayCoverHint => 'Öffnet im Vollbild';

  @override
  String get todayFullContinue => 'Weiter';

  @override
  String get playerPlaying => 'WIRD ABGESPIELT';

  @override
  String get playerPreparing => 'WIRD VORBEREITET';

  @override
  String get playerPaused => 'PAUSIERT';

  @override
  String get playerContinueListening => 'WEITERHÖREN';

  @override
  String get playerPlayingFromQueue => 'AUS DEINER LISTE';

  @override
  String get playerPlayingFromCourse => 'AUS DEM KURS';

  @override
  String get playerSpeed => 'Tempo';

  @override
  String get playerSleep => 'Schlaf';

  @override
  String get sharpenCheckEyebrow => 'Anwenden';

  @override
  String get sharpenCheckRight => 'Richtig';

  @override
  String get sharpenCheckNotQuite => 'Nicht ganz';

  @override
  String get sharpenExerciseEyebrow => 'Diese Woche';

  @override
  String get sharpenExerciseTake => 'Mach ich';

  @override
  String get sharpenExerciseTaken => 'Auf deiner Liste für diese Woche';

  @override
  String get sharpenExerciseDone => 'Als erledigt markieren';

  @override
  String get sharpenExerciseDoneSaid => 'Erledigt. Gut gemacht.';

  @override
  String get sharpenTakeawayTitle => 'Was du mitnimmst';

  @override
  String get sharpenTakeawayLine =>
      'Wähle einen Satz oder schreib deinen eigenen. Er bleibt in deinem Profil.';

  @override
  String get sharpenTakeawayHint => 'In deinen eigenen Worten';

  @override
  String get sharpenTakeawayKeep => 'Behalten';

  @override
  String get sharpenTakeawayKept => 'In deinem Profil gespeichert';

  @override
  String sharpenReviewEyebrow(String title) {
    return 'Zurück aus $title';
  }

  @override
  String get sharpenTakeawaysProfile => 'Was du mitgenommen hast';

  @override
  String paywallTrustLine(String date) {
    return 'Kündige vor dem $date und zahle nichts';
  }

  @override
  String get paywallRemindNote =>
      'Wir erinnern dich 2 Tage vor Ende deines Testzeitraums';

  @override
  String get paywallGetTitle => 'Was du bekommst';

  @override
  String get paywallFaqTitle => 'Fragen';

  @override
  String get paywallFaqIncludeQ => 'Was ist in Astute+ enthalten?';

  @override
  String get paywallFaqIncludeA =>
      'Alle fünf Karten für dich ausgesucht. Ein KI-Assistent, der sie dir auf Deutsch erklärt. Jeder Kurs. Die Bücher in je 15 Minuten, zum Lesen oder Hören. Jede Woche eine Notiz, wo du danebenliegst. Die Karten sind vorerst auf Englisch.';

  @override
  String get paywallFaqRefundQ => 'Kann ich eine Erstattung bekommen?';

  @override
  String get paywallFaqRefundA =>
      'Auf dem iPhone entscheidet Apple: Frag dort an. Auf Android frag Google, oder schreib uns.';

  @override
  String get paywallFaqForgetQ => 'Was, wenn ich das Kündigen vergesse?';

  @override
  String get paywallFaqForgetA =>
      'Wenn dein Handy Astute Benachrichtigungen erlaubt, erinnern wir dich zwei Tage vor Ende eines kostenlosen Testzeitraums. Wirst du trotzdem belastet, kannst du bei Apple oder Google eine Erstattung beantragen.';

  @override
  String get paywallFaqCancelQ => 'Wie kündige ich?';

  @override
  String get paywallFaqCancelA =>
      'Jederzeit in den Abos deines Stores: auf dem iPhone in Einstellungen, unter deinem Namen, dann Abonnements; auf Android im Play Store unter Zahlungen und Abos. Oder in der App: Profil → Einstellungen → Abo verwalten.';

  @override
  String get paywallFaqBeginnerQ => 'Ist es für Anfänger?';

  @override
  String get paywallFaqBeginnerA =>
      'Ja. Die Karten beginnen auf deinem Niveau, passen sich deinen Antworten an, und jede Karte erklärt sich selbst. Vorwissen ist nicht nötig.';

  @override
  String get paywallFaqMissQ => 'Was, wenn ich einen Tag verpasse?';

  @override
  String get paywallFaqMissA =>
      'Nichts geht verloren. Die gelesenen Tage bleiben zum erneuten Öffnen, und die Karten von morgen warten auf dich. Es gibt nichts nachzuholen.';

  @override
  String get paywallReviewsTitle => 'Was Leser sagen';

  @override
  String get paywallReviewSource => 'Google Play';

  @override
  String paywallReviewTranslated(String language) {
    return 'Übersetzt aus: $language';
  }

  @override
  String get paywallLangItalian => 'Italienisch';

  @override
  String get paywallTlToday => 'Heute';

  @override
  String get paywallTlTodayLine =>
      'Voller Zugang: jede Karte, jeder Kurs, jedes Buch';

  @override
  String get paywallTlRemindLine => 'Wir erinnern dich';

  @override
  String get paywallTlAlmostLine => 'Dein Test endet bald';

  @override
  String get paywallTlStartLine =>
      'Dein Abo beginnt, außer du hast mindestens 24 Stunden vorher gekündigt';

  @override
  String paywallHeroTitle(String month) {
    return 'Schärfer bis $month';
  }

  @override
  String paywallHeroPlan(String subjects) {
    return 'Dein Plan: $subjects · 5 Karten am Tag';
  }

  @override
  String get paywallHeroPlanPlain =>
      'Dein Plan: 5 Karten am Tag, auf deinem Niveau';

  @override
  String paywallFinishBy(String date) {
    return 'Schließ deinen Weg bis $date ab';
  }

  @override
  String get paywallBilledMonthly => 'monatlich abgerechnet';

  @override
  String paywallCancelBefore(String date) {
    return 'Kündige 24 Stunden vor dem $date, zahl nichts';
  }

  @override
  String paywallTryFor(String price) {
    return 'Für $price testen';
  }

  @override
  String get paywallContinue => 'Weiter';

  @override
  String get paywallTrialHowTitle => 'So funktioniert dein Gratis-Test';

  @override
  String get paywallCompareTitle => 'Gratis vs. Astute+';

  @override
  String get paywallCompareFree => 'Gratis';

  @override
  String get paywallCompareDaily => 'Fünf Karten am Tag';

  @override
  String get paywallCompareWeekly => 'Die Bücher der Woche';

  @override
  String get libraryTitle => 'Bibliothek';

  @override
  String libraryBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Bücher',
      one: '1 Buch',
    );
    return '$_temp0';
  }

  @override
  String get libraryMyList => 'Gespeichert';

  @override
  String get libraryStarted => 'Begonnen';

  @override
  String get libraryFinished => 'Gelesen';

  @override
  String get libraryEmptyMyList =>
      'Speichere ein Buch auf seiner Seite, um es später zu lesen.';

  @override
  String get libraryEmptyStarted => 'Bücher, die du beginnst, erscheinen hier.';

  @override
  String get libraryEmptyFinished =>
      'Bücher, die du zu Ende liest, erscheinen hier.';

  @override
  String get libraryBrowseBooks => 'Bücher entdecken';

  @override
  String libraryProfileValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Bücher auf deiner Liste',
      one: '1 Buch auf deiner Liste',
      zero: 'Deine Bücher und Karten',
    );
    return '$_temp0';
  }

  @override
  String get bookAddToList => 'Auf meine Liste';

  @override
  String get bookRemoveFromList => 'Von meiner Liste entfernen';

  @override
  String get bookAddedToList => 'Auf deiner Liste gespeichert';

  @override
  String get bookRemovedFromList => 'Von deiner Liste entfernt';

  @override
  String sjKicker(String subject) {
    return 'Deine Reise in $subject';
  }

  @override
  String sjIdeasIn(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ideen gelernt in $subject',
      one: 'Idee gelernt in $subject',
    );
    return '$_temp0';
  }

  @override
  String get sjRight => 'Richtig';

  @override
  String get sjThisWeek => 'Diese Woche';

  @override
  String get sjToReview => 'Zu wiederholen';

  @override
  String get sjWeeks => 'Deine letzten acht Wochen';

  @override
  String get sjWeeksLine => 'Gelernte Ideen pro Woche';

  @override
  String sjWeeksEmpty(String subject) {
    return 'Lies ein paar Karten aus $subject, dann füllen sich hier deine Wochen.';
  }

  @override
  String sjLessons(int done, int total) {
    return '$done von $total Lektionen';
  }

  @override
  String get sjContinue => 'Weiter';

  @override
  String get sjFinished => 'Fertig';

  @override
  String sjReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Ideen zum Wiederholen',
      one: 'Eine Idee zum Wiederholen',
    );
    return '$_temp0';
  }

  @override
  String get sjReviewLine =>
      'Beantworte sie noch einmal, bevor sie verblassen.';

  @override
  String sjLockedTitle(String subject) {
    return 'Sieh deine ganze Reise in $subject';
  }

  @override
  String sjLockedLine(String subject) {
    return 'Jeder Schritt des Weges, deine Trefferquote, deine Wochen und was du wiederholen solltest. Alles in $subject.';
  }

  @override
  String get sjUnlock => 'Mit Astute+ freischalten';

  @override
  String coursesIndexLine(int subjects, int courses) {
    return '$subjects Fächer · $courses Kurse';
  }

  @override
  String coursesSubjectLine(int courses, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      courses,
      locale: localeName,
      other: '$courses Kurse',
      one: 'Ein Kurs',
    );
    return '$_temp0 · $lessons Lektionen';
  }

  @override
  String get voiceLimitEyebrow => 'Hören';

  @override
  String get voiceLimitFreeTitle => 'Das war das kostenlose Hören für heute';

  @override
  String get voiceLimitFreeBody =>
      'Im kostenlosen Plan hörst du jeden Tag ein paar Meldungen und Lektionen. Mit Astute+ hörst du einfach weiter.';

  @override
  String get voiceLimitFreeAction => 'Weiterhören mit Astute+';

  @override
  String get voiceLimitNotNow => 'Nicht jetzt';

  @override
  String get voiceLimitPlusTitle => 'Für heute hast du richtig viel gehört';

  @override
  String voiceLimitPlusBody(String when) {
    return 'Das Hören ist $when wieder da. Lesen kannst du alles schon jetzt.';
  }

  @override
  String voiceLimitAtTime(String time) {
    return 'um $time';
  }

  @override
  String voiceLimitTomorrowAt(String time) {
    return 'morgen um $time';
  }

  @override
  String get voiceLimitOk => 'Verstanden';

  @override
  String get voiceUnavailableTitle => 'Hören ist gerade nicht verfügbar';

  @override
  String get voiceUnavailableBody =>
      'Versuch es gleich noch einmal. Bis dahin kannst du jede Meldung und Lektion lesen.';

  @override
  String get voiceOfflineTitle => 'Astute ist gerade nicht erreichbar';

  @override
  String get voiceOfflineBody =>
      'Prüf deine Verbindung und tippe dann noch einmal auf Abspielen.';

  @override
  String get voiceTomorrowTitle => 'Hören geht morgen wieder';

  @override
  String get voiceTomorrowBody =>
      'Über diese Verbindung wurde heute schon viel gehört. Bis dahin kannst du jede Meldung und Lektion lesen.';

  @override
  String get coursesEmptyTitle => 'Die Kurse sind unterwegs';

  @override
  String get coursesEmptyLine =>
      'Lange Kurse zum Lesen und Hören werden gerade geschrieben. Die Kurse und die Bücher sind schon da.';

  @override
  String get lessonSources => 'Quellen';

  @override
  String get lessonKindRead => 'Lesen';

  @override
  String get lessonKindListen => 'Hören';

  @override
  String get lessonKindWatch => 'Ansehen';

  @override
  String coursesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kurse',
      one: '1 Kurs',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Lektionen',
      one: '1 Lektion',
    );
    return '$_temp0';
  }

  @override
  String partsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Teile',
      one: '1 Teil',
    );
    return '$_temp0';
  }

  @override
  String lessonsDoneOf(int done, int total) {
    return '$done von $total Lektionen geschafft';
  }

  @override
  String doneOf(int done, int total) {
    return '$done von $total geschafft';
  }

  @override
  String hoursLabel(int h) {
    return '$h Std.';
  }

  @override
  String hoursMinutesLabel(int h, int m) {
    return '$h Std. $m Min.';
  }

  @override
  String get courseStart => 'Kurs starten';

  @override
  String get courseStartAgain => 'Neu beginnen';

  @override
  String courseContinueLesson(int n) {
    return 'Weiter · Lektion $n';
  }

  @override
  String get courseListenRest => 'Den Rest anhören';

  @override
  String get courseListenAll => 'Den Kurs anhören';

  @override
  String coursePart(int n) {
    return 'Teil $n';
  }

  @override
  String lessonNumberA11y(String title, int n) {
    return '$title, Lektion $n';
  }

  @override
  String get lessonDoneA11y => 'erledigt';

  @override
  String get lessonLockedA11y => 'gesperrt';

  @override
  String get lessonLockedFirst => 'Schließ zuerst die Lektion davor ab.';

  @override
  String lessonOfTotal(int n, int total) {
    return 'Lektion $n von $total';
  }

  @override
  String get lessonFinishCourse => 'Kurs abschließen';

  @override
  String get lessonDoneNext => 'Fertig, weiter';

  @override
  String get lessonListen => 'Diese Lektion anhören';

  @override
  String get audioForward15 => '15 Sekunden vor';

  @override
  String get renewCancelIos =>
      'Verlängert sich, bis du in den Einstellungen kündigst.';

  @override
  String get renewCancelAndroid =>
      'Verlängert sich, bis du in Google Play kündigst.';

  @override
  String learnForShelf(String skill) {
    return 'Lernziel: $skill';
  }

  @override
  String get learnForLine => 'Karten für das, was du lernen willst.';

  @override
  String get libraryForYou => 'Für dich';

  @override
  String get threePicked => 'Heute für dich ausgewählt. Etwa eine Minute.';

  @override
  String get slotTitle => 'Heute ausgewählt';

  @override
  String get slotSame => 'Heute für alle gleich.';

  @override
  String get slotPicked => 'Heute für dich ausgewählt.';

  @override
  String get slotOpen => 'Öffnen';

  @override
  String get slotWatch => 'Ansehen';

  @override
  String slotHead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen. Ein Ergebnis.',
      one: 'Eine Frage. Ein Ergebnis.',
    );
    return '$_temp0';
  }

  @override
  String get messageHide => 'Diese Nachricht ausblenden';

  @override
  String get messageOpen => 'Öffnen';

  @override
  String get messageNotNow => 'Nicht jetzt';

  @override
  String get playerBack15 => '15 Sekunden zurück';

  @override
  String get playerForward15 => '15 Sekunden vor';

  @override
  String get archiveSearchEvery => 'Alle Karten durchsuchen';

  @override
  String get crowdTitle => 'So haben die Leser geantwortet';

  @override
  String get crowdTodayTitle => 'So haben die Spieler heute geantwortet';

  @override
  String get crowdSidesTitle => 'Was die anderen sagen';

  @override
  String crowdRight(int pct) {
    return '$pct% lagen richtig';
  }

  @override
  String crowdAnswers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count Antworten',
      one: '1 Antwort',
    );
    return '$_temp0';
  }

  @override
  String crowdPlayers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count Spieler heute',
      one: '1 Spieler heute',
    );
    return '$_temp0';
  }

  @override
  String crowdFewSoFar(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bisher haben $count Leser geantwortet.',
      one: 'Bisher hat 1 Leser geantwortet.',
    );
    return '$_temp0';
  }

  @override
  String crowdPct(int pct) {
    return '$pct%';
  }

  @override
  String get crowdYou => 'Du';

  @override
  String get crowdRightAnswer => 'Richtige Antwort';

  @override
  String get crowdAnswerMark => 'Antwort';

  @override
  String crowdMedian(String value) {
    return 'Mittlere Schätzung: $value';
  }

  @override
  String crowdAverage(String value) {
    return 'Durchschnitt: $value';
  }

  @override
  String crowdSameSide(int pct) {
    return '$pct% sind auf deiner Seite';
  }

  @override
  String get crowdTooLow => 'Zu niedrig';

  @override
  String get crowdTooHigh => 'Zu hoch';

  @override
  String subjLevelNode(int n) {
    return 'Level $n';
  }

  @override
  String subjLevelToNext(int n, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte',
      one: '1 Punkt',
    );
    return 'Noch $_temp0 bis Level $next';
  }

  @override
  String subjLevelRead(String subject) {
    return '$subject lesen';
  }

  @override
  String get subjLevelDone => 'Fertig';

  @override
  String subjLevelUpLine(String subject, int n) {
    return '$subject, Level $n';
  }

  @override
  String subjLevelUpTitle(String tier) {
    return 'Dein neuer Rang: $tier.';
  }

  @override
  String get subjLevelUpGo => 'Weiter';

  @override
  String get subjTier1 => 'Neugierig';

  @override
  String get subjTier2 => 'Begeistert';

  @override
  String get subjTier3 => 'Bewandert';

  @override
  String get subjTier4 => 'Gelehrt';

  @override
  String get subjTier5 => 'Meisterhaft';

  @override
  String cardLevelChip(int n) {
    return 'LV. $n';
  }

  @override
  String dayEndKicker(String day, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten',
      one: '1 Karte',
    );
    return '$day · $_temp0';
  }

  @override
  String dayEndAll(String w, int n) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'three': 'Du hast alle drei gelesen.',
      'four': 'Du hast alle vier gelesen.',
      'five': 'Du hast alle fünf gelesen.',
      'six': 'Du hast alle sechs gelesen.',
      'other': 'Du hast alle $n gelesen.',
    });
    return '$_temp0';
  }

  @override
  String dayEndSome(int read, int n) {
    return '$read von $n Karten gelesen.';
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
      other: 'Noch $n Punkte in $subject',
      one: 'Noch ein Punkt in $subject',
    );
    return '$_temp0';
  }

  @override
  String dayEndNextTier(String tier) {
    return 'und dein neuer Rang: $tier.';
  }

  @override
  String dayEndNextLevel(int n) {
    return 'und du erreichst Level $n.';
  }

  @override
  String get dayEndGo => 'Bis morgen';

  @override
  String get improvingKickerFirst => 'Deine erste Woche';

  @override
  String get improvingKicker => 'Die letzten Tage';

  @override
  String improvingTitle(String subject) {
    return 'In $subject antwortest du besser.';
  }

  @override
  String get improvingTitleAll => 'Du antwortest besser.';

  @override
  String get improvingOutOf => 'von 10';

  @override
  String improvingDelta(int n, String day) {
    return '+$n seit $day';
  }

  @override
  String get improvingCaption => 'richtige Antworten in den letzten Tagen';

  @override
  String get improvingToday => 'Heute';

  @override
  String get improvingAlso => 'Hier auch';

  @override
  String improvingRowOutOf(int n) {
    return '$n von 10';
  }

  @override
  String get improvingGo => 'Weiter';

  @override
  String get weekGoalKicker => 'Diese Woche';

  @override
  String weekGoalTitle(String w) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'zero': 'Noch kein Tag.',
      'one': 'Ein Tag von sieben.',
      'two': 'Zwei Tage von sieben.',
      'three': 'Drei Tage von sieben.',
      'four': 'Vier Tage von sieben.',
      'five': 'Fünf Tage von sieben.',
      'six': 'Sechs Tage von sieben.',
      'other': 'Sieben Tage von sieben.',
    });
    return '$_temp0';
  }

  @override
  String weekGoalNeed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Tage, dann ist die Woche voll.',
      one: 'Noch ein Tag, dann ist die Woche voll.',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalFull => 'Wochenziel erreicht.';

  @override
  String get weekGoalMissed =>
      'Diese Woche wird nicht mehr voll. Montag geht es neu los.';

  @override
  String get weekGoalToday => 'heute';

  @override
  String weekGoalRun(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n volle Wochen in Folge',
      one: 'Eine volle Woche',
      zero: 'Noch keine volle Woche',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalRunNext => 'Diese kann die nächste sein.';

  @override
  String weekGoalJollies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Joker. ',
      one: '1 Joker. ',
      zero: 'Noch kein Joker. ',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalJollyHow =>
      'Jeder deckt einen verpassten Tag. Für jede volle Woche bekommst du einen.';

  @override
  String get weekGoalGo => 'Weiter';

  @override
  String weekGoalNudgeTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ab morgen $n Tage bis zur vollen Woche',
      one: 'Ein Tag bis zur vollen Woche',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalNudgeBody => 'Morgen genügen fünf Karten.';

  @override
  String get journeyChapterWeekGoal => 'Das Wochenziel';

  @override
  String get journeyChapterLevels => 'Level';

  @override
  String get lessHintTitle => 'Nicht dein Ding?';

  @override
  String lessHintBody(String subject) {
    return 'Zieh sie nach unten. Ab morgen weniger Karten zu $subject.';
  }

  @override
  String get lessHintOk => 'Verstanden';

  @override
  String lessToast(String subject) {
    return 'Weniger Karten zu $subject';
  }

  @override
  String get lessToastWhen => 'Ab morgen';

  @override
  String understoodLess(String subject) {
    return 'Weniger $subject.';
  }

  @override
  String understoodMonth(int after, int before) {
    return 'Ab morgen etwa $after im Monat statt $before. Den Platz bekommen deine anderen Fächer.';
  }

  @override
  String get understoodOk => 'Passt';

  @override
  String get understoodChange => 'Mix ändern';

  @override
  String get suggestEyebrow => 'Diese Woche';

  @override
  String suggestLine(int n, String genre) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Du hast $n Karten zu $genre bis zum Ende gelesen.',
      one: 'Du hast eine Karte zu $genre bis zum Ende gelesen.',
    );
    return '$_temp0';
  }

  @override
  String suggestMore(String genre) {
    return 'Mehr $genre';
  }

  @override
  String get suggestNo => 'Nein, danke';

  @override
  String suggestDone(String genre) {
    return 'Ab morgen mehr $genre';
  }

  @override
  String get skillsHubTitle => 'Fähigkeiten';

  @override
  String get skillsHubLine => 'Nicht was du weißt, sondern was du kannst.';

  @override
  String get skillsHubTop => 'Am stärksten';

  @override
  String skillsHubWeek(String n) {
    return '$n diese Woche';
  }

  @override
  String get skillsHubPick => 'Wähle, was du trainierst';

  @override
  String get skillMoves => 'Was sie trainiert';

  @override
  String skillMoveRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Karten gelesen',
      one: '1 Karte gelesen',
      zero: 'Noch zu entdecken',
    );
    return '$_temp0';
  }

  @override
  String get skillCards => 'Karten';

  @override
  String get skillBooks => 'Bücher zum Trainieren';

  @override
  String get skillBooksStart => 'Hier anfangen';

  @override
  String get skillTodayDone => 'Das Training für heute ist geschafft.';

  @override
  String get skillTodayMore => 'Weiter trainieren';

  @override
  String get skillMoveNew => 'Noch nicht probiert';

  @override
  String get skillTrain => '5 Minuten trainieren';

  @override
  String get areaCanDo => 'Was du danach kannst';

  @override
  String get areaContinue => 'Weg fortsetzen';

  @override
  String get areaStart => 'Weg beginnen';

  @override
  String get areaStepDone => 'Fertig';

  @override
  String get firstPairsTitle => 'Welche würdest du öffnen?';

  @override
  String get firstPairsBody =>
      'Tippe auf die, die dich reizt. Vier schnelle Entscheidungen.';

  @override
  String get firstPairsNeither => 'Keine von beiden';

  @override
  String get firstMirrorTitle => 'Das haben wir über dich verstanden';

  @override
  String firstMirrorLoves(String subjects) {
    return 'Dich zieht es zu: $subjects.';
  }

  @override
  String get firstMirrorOpen =>
      'Du bist für alles offen, also fangen wir breit an.';

  @override
  String get firstMirrorToday =>
      'Deine fünf für heute bauen darauf auf. Mit jedem Lesetag passen sie besser zu dir.';

  @override
  String get firstMirrorWhen => 'Wann passt es dir morgen?';

  @override
  String get firstMirrorFix => 'Das bin ich nicht. Ändern';

  @override
  String get skillsPickLine => 'Wähle, worin du besser werden willst.';

  @override
  String get sixthMore => 'Nach fünf ist nicht Schluss.';

  @override
  String get sixthMoreLine => 'In Entdecken warten neue Karten und Bücher.';

  @override
  String get goalsTitle => 'Kurse';

  @override
  String get goalsLine => 'Je ein Ziel, Schritt für Schritt.';

  @override
  String goalStep(int n) {
    return 'Schritt $n';
  }

  @override
  String get goalFirst => 'Wo stehst du jetzt?';

  @override
  String get goalFirstLine => 'Drei Fragen vor dem Start';

  @override
  String get goalProve => 'Zeig es';

  @override
  String get goalProveLine => 'Neue Fragen, keine Hilfe';

  @override
  String get goalStart => 'Starten';

  @override
  String get goalGoOn => 'Weiter';

  @override
  String get goalUnlock => 'Alle Kurse freischalten';

  @override
  String get goalFreeLine =>
      'Der erste Kurs, den du beginnst, ist komplett gratis.';

  @override
  String goalScore(int n, int m) {
    return '$n von $m';
  }

  @override
  String get goalBefore => 'Vorher';

  @override
  String get goalNow => 'Jetzt';

  @override
  String get goalNotYet => 'Noch nicht ganz.';

  @override
  String get goalNotYetLine =>
      'Geh die Schritte noch einmal durch, dann kommen neue Fragen.';

  @override
  String get goalAgain => 'Noch einmal durchgehen';

  @override
  String get goalNext => 'Nächsten Kurs wählen';

  @override
  String get goalReached => 'Ziel erreicht';

  @override
  String get goalSaid => 'Deine erste Antwort';

  @override
  String get goalTry => 'Probier es';

  @override
  String get goalLater => 'Eine Woche später';

  @override
  String get goalLaterLine => 'Um zu sehen, ob es geblieben ist';

  @override
  String get goalKept => 'Es ist geblieben.';

  @override
  String get hardTitle => 'Die meisten liegen hier falsch';

  @override
  String get hardLine => 'Und du?';

  @override
  String get hardRight => 'lagen richtig';

  @override
  String get journeySaySure => 'Wie sicher du dir bist';

  @override
  String get journeyAreRight => 'Wie oft du richtig liegst';

  @override
  String get newsAsk => 'Frag zu dieser Meldung';

  @override
  String get newsAskMatters => 'Warum ist das wichtig?';

  @override
  String get newsAskNext => 'Wie geht es weiter?';

  @override
  String get newsAskMe => 'Was ändert sich für mich?';

  @override
  String get newsAskMore => 'Frag weiter…';

  @override
  String get newsAskNote => 'Von KI aus dieser Meldung. Sie kann irren.';

  @override
  String lessonUpNext(int n, int total) {
    return 'Als Nächstes · Lektion $n von $total';
  }

  @override
  String firstDayOfGoal(String n, String goal) {
    return '$n / $goal';
  }

  @override
  String get aiWordsTitle => 'Darf das an Claude gehen?';

  @override
  String get aiWordsBody =>
      'Was du schreibst, geht an Claude, die KI von Anthropic, ohne deinen Namen. Für die Wochennotiz gehen auch deine Zahlen der Woche mit. Du kannst es jederzeit ändern: Profil → Einstellungen.';

  @override
  String get aiWordsYes => 'Ja, senden';

  @override
  String get aiWordsRow => 'Fragen an die KI';

  @override
  String get aiWordsRowLine =>
      'Was du dem Assistenten schreibst und deine Zahlen für die Wochennotiz gehen an Claude, die KI von Anthropic. Nie dein Name.';

  @override
  String get perkListenTitle => 'Hören statt lesen';

  @override
  String get perkListenLine =>
      'Die fünf des Tages und die Bücher, auf Englisch vorgelesen, auch bei gesperrtem Bildschirm.';

  @override
  String paywallFiveDiff(int n) {
    return 'Gratis sind $n von 5 für dich ausgesucht. Mit Astute+ alle 5.';
  }

  @override
  String get paywallListenTitle => 'Hör alle fünf,\njeden Tag.';

  @override
  String get paywallListenMark => 'alle fünf,';

  @override
  String get paywallListenLine =>
      'Gratis die erste des Tages. Mit Astute+ alle fünf, und die Bücher.';

  @override
  String get paywallAskTitle => 'Lass dir jede Karte\nerklären.';

  @override
  String get paywallAskMark => 'erklären.';

  @override
  String get paywallAskLine =>
      'Eine KI antwortet: einfach gesagt, von beiden Seiten oder auf deine Frage.';

  @override
  String get paywallBooksTitle => 'Jedes Buch,\nin 15 Minuten.';

  @override
  String get paywallBooksMark => '15 Minuten.';

  @override
  String get paywallBooksLine =>
      'Gratis die Bücher der Woche. Mit Astute+ alle, zum Lesen oder Hören.';

  @override
  String get restoreShort => 'Wiederherstellen';

  @override
  String get termsShort => 'Bedingungen';

  @override
  String get privacyShort => 'Datenschutz';

  @override
  String get playerOptions => 'Weitere Optionen';

  @override
  String get playerAtEnd => 'Am Ende';

  @override
  String get playerAtTheEnd => 'Am Ende';

  @override
  String get playerQueue => 'Liste';

  @override
  String get playerUpNext => 'Als Nächstes';

  @override
  String get playerNothingNext => 'Danach kommt nichts';

  @override
  String playerItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Titel',
      one: '1 Titel',
    );
    return '$_temp0';
  }

  @override
  String get playerAutoplay => 'Autoplay';

  @override
  String get playerPlayNow => 'Jetzt abspielen';

  @override
  String get playerPlayNext => 'Als Nächstes abspielen';

  @override
  String get playerRemove => 'Aus der Liste entfernen';

  @override
  String get playerRestart => 'Von vorn abspielen';

  @override
  String get playerQueueEmpty =>
      'Füge Lektionen mit „Als Nächstes abspielen“ hinzu.';

  @override
  String get playerCourseEnds => 'Der Kurs endet hier.';

  @override
  String get playerStarted => 'angefangen';

  @override
  String get playerSleepTimer => 'Einschlaftimer';

  @override
  String playerStopsIn(String time) {
    return 'Stoppt in $time';
  }

  @override
  String get playerSleepLine =>
      'Die Stimme wird leiser. Du machst dort weiter.';

  @override
  String get playerSleepOff => 'Aus';

  @override
  String get playerSleepTurnOff => 'Ausschalten';

  @override
  String get playerMinUnit => 'Min.';

  @override
  String get playerHourUnit => 'Stunde';

  @override
  String playerMinutesSaid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Minuten',
      one: '1 Minute',
    );
    return '$_temp0';
  }

  @override
  String get playerHourSaid => '1 Stunde';

  @override
  String get playerEndLesson => 'Ende dieser Lektion';

  @override
  String get playerEndPart => 'Ende dieses Teils';

  @override
  String get playerEndPartShort => 'Am Teilende';

  @override
  String playerLessonIn(int n, String course) {
    return 'Lektion $n · $course';
  }

  @override
  String get courseInProgress => 'BEGONNEN';

  @override
  String get cardHint => 'TIPP';

  @override
  String get recordShareTitle => 'Teile deine Bilanz';

  @override
  String get recordSharePrivate => 'Deine Antworten siehst nur du';

  @override
  String get recordCardHead => 'MEINE BILANZ';

  @override
  String recordSaid(String pct) {
    return 'Ich war mir zu $pct sicher.';
  }

  @override
  String recordRight(String pct) {
    return 'Richtig lag ich in $pct der Fälle.';
  }

  @override
  String recordEven(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Auf $n Punkte genau',
      one: 'Auf 1 Punkt genau',
    );
    return '$_temp0';
  }

  @override
  String recordOver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte zu sicher',
      one: '1 Punkt zu sicher',
    );
    return '$_temp0';
  }

  @override
  String recordUnder(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Punkte zu unsicher',
      one: '1 Punkt zu unsicher',
    );
    return '$_temp0';
  }

  @override
  String recordCalls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Antworten',
      one: '1 Antwort',
    );
    return '$_temp0';
  }

  @override
  String recordMissing(String what) {
    return 'Fehlt mir noch: $what';
  }

  @override
  String recordShareWords(String calls, int said, int right, String verdict) {
    return 'Mein Urteil, gemessen an $calls:\n\nIch war mir zu $said % sicher.\nRichtig lag ich in $right % der Fälle.\n$verdict.\n\nWie nah kämst du ran?';
  }

  @override
  String get notifyDailyName => 'Tägliche Karten';

  @override
  String get notifyDailyLine => 'Der Hinweis, dass deine fünf bereit sind.';

  @override
  String get notifyVoiceName => 'Vorgelesene Lektionen';

  @override
  String get notifyVoiceLine => 'Was gerade läuft, mit den Tasten.';

  @override
  String get firstDaysTitle => 'Deine ersten Tage';

  @override
  String get firstDaysBest => 'Die beste Karte bisher';

  @override
  String get firstOfferPlusLineAi =>
      'Alle fünf Karten für dich ausgesucht, jeder Kurs, Bücher in 15 Minuten und ein Assistent für jede Karte.';

  @override
  String get skillsAskLine =>
      'In Entdecken findest du dann Karten und Bücher dazu. Ändern kannst du es jederzeit im Profil.';

  @override
  String get sixthCourseFree => 'Dein erster Kurs ist gratis.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String pathChapterOf(int n, int total) {
    return 'Kapitel $n von $total';
  }

  @override
  String pathStepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Schritte',
      one: '1 Schritt',
    );
    return '$_temp0';
  }

  @override
  String pathMoreSteps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n weitere Schritte',
      one: '1 weiterer Schritt',
    );
    return '$_temp0';
  }

  @override
  String pathQuestionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Fragen',
      one: '1 Frage',
    );
    return '$_temp0';
  }

  @override
  String get pathCheck => 'Prüf dich selbst';

  @override
  String get pathWalked => 'Du hast diesen Weg geschafft.';

  @override
  String get pathFreeNote => 'Der erste Schritt jedes Weges ist gratis.';

  @override
  String get pathOpenAll => 'Alle Wege öffnen';

  @override
  String get pathStepDone => 'Schritt geschafft.';

  @override
  String get pathChapterDone => 'Kapitel geschafft.';

  @override
  String get pathBack => 'Zurück zum Weg';

  @override
  String pathStepMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Noch $n Karten in diesem Schritt',
      one: 'Noch eine Karte in diesem Schritt',
    );
    return '$_temp0';
  }

  @override
  String get pathStepMoreLine =>
      'Mit Astute+ gehört dir jeder Weg, vom ersten Schritt bis zum letzten.';

  @override
  String get pathCheckAll => 'Alles ist hängen geblieben.';

  @override
  String get pathCheckMost => 'Das meiste ist hängen geblieben.';

  @override
  String get pathCheckSome =>
      'Einiges ist entwischt. Lies das Kapitel noch einmal und versuch andere Fragen.';

  @override
  String get pathCheckAgain => 'Andere Fragen versuchen';

  @override
  String get yourPaths => 'Deine Wege';

  @override
  String get everyPath => 'Alle Wege';

  @override
  String get booksAndCourses => 'Bücher & Kurse';

  @override
  String get craftingFive => 'Deine ersten fünf werden ausgewählt…';

  @override
  String get giftEndRight => 'Antworten richtig';

  @override
  String giftEndSubjects(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Fächer',
      one: 'Fach',
    );
    return '$_temp0';
  }

  @override
  String get giftLossBooks =>
      'Die Gratis-Bücher der Woche und dein erster Kurs. Die anderen bleiben bei Astute+.';

  @override
  String get topTenTitle => 'Astutes Top Ten';

  @override
  String get topTenLine => 'Die zehn, die wir Freunden zuerst zeigen.';

  @override
  String get topTenLineMonday =>
      'Die zehn, die wir Freunden zuerst zeigen. Jeden Montag neu.';

  @override
  String get topTenAllRead => 'Alle zehn gelesen.';

  @override
  String get topTenAllReadMonday =>
      'Alle zehn gelesen. Am Montag kommen zehn neue.';

  @override
  String dailyTomorrow(String what) {
    return 'Morgen: $what';
  }

  @override
  String pathFirst(String step) {
    return 'Zuerst kommt: $step.';
  }

  @override
  String get pathFirstLine =>
      'Im Gratis-Tarif öffnet sich jeder Schritt, sobald du den davor geschafft hast. Mit Astute+ kannst du vorausspringen.';

  @override
  String get pathSkipAhead => 'Mit Astute+ vorausspringen';

  @override
  String get booksOfTheWeek => 'Bücher der Woche';

  @override
  String get booksNewMonday => 'Jeden Montag neue';

  @override
  String threeGotWrong(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said von $of lagen falsch',
      zero: 'Alle anderen lagen auch richtig',
    );
    return '$_temp0';
  }

  @override
  String threeGotWrongToo(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said von $of lagen auch falsch',
      zero: 'Alle anderen lagen richtig',
    );
    return '$_temp0';
  }

  @override
  String threeCloserThan(int beaten, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      beaten,
      locale: localeName,
      other: 'Näher dran als $said von $of',
      zero: 'Alle anderen waren näher dran',
    );
    return '$_temp0';
  }

  @override
  String get threeAmongFirst => 'Du gehörst heute zu den Ersten';

  @override
  String get widgetStreakTitle => 'Tage in Serie';

  @override
  String get nudgeAnswerTitle => 'Die Antwort ist da';

  @override
  String get trialEndEyebrow => 'Deine Gratistage sind vorbei';

  @override
  String courseNextIn(String subject) {
    return 'Als Nächstes in $subject';
  }

  @override
  String get courseAnother => 'Einen anderen wählen';

  @override
  String get pathLabel => 'Weg';

  @override
  String chaptersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Kapitel',
      one: '1 Kapitel',
    );
    return '$_temp0';
  }

  @override
  String pathStepOf(int at, int of) {
    return 'Schritt $at von $of';
  }

  @override
  String get pathNextStep => 'Nächster Schritt';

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
  String get startReadySilent => 'Aus';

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
  String get pathWhole => 'Der ganze Weg';

  @override
  String get pathWhereYouAre => 'Zurück zu deiner Stelle';

  @override
  String get pathNextTopic => 'Nächstes Thema';

  @override
  String pathTopicOf(int n, int total) {
    return 'Thema $n von $total';
  }

  @override
  String get lessonDraft => 'Diese Lektion wird noch geschrieben.';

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
