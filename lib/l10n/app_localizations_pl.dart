// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get appName => 'Astute';

  @override
  String get plusName => 'Astute+';

  @override
  String get tabToday => 'Dziś';

  @override
  String get tabExplore => 'Odkrywaj';

  @override
  String get tabProfile => 'Profil';

  @override
  String couldNotSignInCarryOn(String label) {
    return 'Nie udało się zalogować przez $label. Możesz działać dalej bez konta.';
  }

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dni',
      many: '$n dni',
      few: '$n dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get freezeKeptStreak => 'Zamrożenie uratowało serię';

  @override
  String countWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'jedna',
      '2': 'dwie',
      '3': 'trzy',
      '4': 'cztery',
      '5': 'pięć',
      '6': 'sześć',
      '7': 'siedem',
      '8': 'osiem',
      '9': 'dziewięć',
      '10': 'dziesięć',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String dayTitle(int n) {
    return 'Dzień $n';
  }

  @override
  String shelfEyebrow(String word) {
    return 'DZISIEJSZE $word';
  }

  @override
  String get tapToFlip => 'DOTKNIJ, BY ODWRÓCIĆ';

  @override
  String get shareThisCard => 'Udostępnij tę kartę';

  @override
  String get removeFromSaved => 'Usuń z zachowanych';

  @override
  String get saveThisPill => 'Zachowaj tę kartę';

  @override
  String get shareThisPill => 'Udostępnij tę kartę';

  @override
  String get share => 'Udostępnij';

  @override
  String cardOf(int k, int n) {
    return 'Karta $k z $n';
  }

  @override
  String tomorrowsFiveOpenIn(String when) {
    return 'Jutrzejsza piątka · za $when';
  }

  @override
  String topicOpensTomorrow(String topic, String when) {
    return 'Jutro: $topic · za $when';
  }

  @override
  String get exploreTodaysBest => 'Odkryj to, co dziś najlepsze';

  @override
  String magicUnlock(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return 'Wypróbuj $_temp0 za darmo';
  }

  @override
  String get getPlus => 'Przejdź na Astute+';

  @override
  String nothingInYet(String subject) {
    return 'W $subject jeszcze nic nie ma.';
  }

  @override
  String get here => 'tej sekcji';

  @override
  String get todaysShelf => 'Dzisiejsza półka';

  @override
  String get sameForEveryone => 'Ta sama dla wszystkich, i tylko dziś';

  @override
  String becauseSitsAtFull(String name) {
    return 'Bo $name jest na maksimum';
  }

  @override
  String get olderFromTurnedUp => 'Starsze karty z tematów, które podkręciłeś';

  @override
  String moreOn(String name) {
    return 'Więcej o $name';
  }

  @override
  String get subjectReadMost => 'Temat, o którym czytałeś najwięcej';

  @override
  String monthOf(String name) {
    return 'Miesiąc z $name';
  }

  @override
  String get somewhereToStart => 'Punkt startu, który nie jest dzisiaj';

  @override
  String get searchEveryCard => 'Szukaj we wszystkich kartach';

  @override
  String nothingForYet(String query) {
    return 'Jeszcze nic dla „$query”.';
  }

  @override
  String matching(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pasującej',
      many: '$n pasujących',
      few: '$n pasujące',
      one: '$n pasująca',
    );
    return '$_temp0';
  }

  @override
  String get all => 'Wszystkie';

  @override
  String get theArchive => 'Archiwum';

  @override
  String results(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wyników',
      many: '$n wyników',
      few: '$n wyniki',
      one: '1 wynik',
    );
    return '$_temp0';
  }

  @override
  String cardsTapADay(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n karty. Dotknij dnia, żeby go otworzyć.',
      many: '$n kart. Dotknij dnia, żeby go otworzyć.',
      few: '$n karty. Dotknij dnia, żeby go otworzyć.',
      one: '$n karta. Dotknij dnia, żeby go otworzyć.',
    );
    return '$_temp0';
  }

  @override
  String get whatYouHaveCovered => 'Co już masz za sobą';

  @override
  String searchNCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Szukaj wśród $n karty',
      many: 'Szukaj wśród $n kart',
      few: 'Szukaj wśród $n kart',
      one: 'Szukaj wśród $n karty',
    );
    return '$_temp0';
  }

  @override
  String get cancel => 'Anuluj';

  @override
  String nCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kart',
      many: '$n kart',
      few: '$n karty',
      one: '1 karta',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => 'Wczoraj';

  @override
  String get noPillsMatchFilter =>
      'Żadna karta nie pasuje jeszcze do tego filtra.';

  @override
  String nothingForTryTopic(String query) {
    return 'Nic dla „$query”. Spróbuj tematu.';
  }

  @override
  String get saved => 'Zachowane';

  @override
  String get removedFromSaved => 'Usunięto z zachowanych.';

  @override
  String get undo => 'Cofnij';

  @override
  String get nothingKeptYet => 'Jeszcze nic nie zachowano';

  @override
  String nInTopic(int n, String topic) {
    return '$n w $topic';
  }

  @override
  String get keepTheOnesYoullUse => 'Zachowuj te, których naprawdę użyjesz';

  @override
  String get backToTodaysFive => 'Wróć do dzisiejszej piątki';

  @override
  String get archive => 'Archiwum';

  @override
  String get yourWeek => 'Twój tydzień';

  @override
  String get nothingThisWeekYet =>
      'W tym tygodniu jeszcze nic. Pięć kart go zaczyna.';

  @override
  String keptDaysOfSeven(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return 'Zaliczony — $_temp0 z siedmiu.';
  }

  @override
  String daysOfSevenFiveKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dni z siedmiu.',
      many: '$days dni z siedmiu.',
      few: '$days dni z siedmiu.',
      one: '1 dzień z siedmiu.',
    );
    return '$_temp0 Pięć zalicza tydzień.';
  }

  @override
  String get howSureAgainstHowRight => 'Jak pewnie, kontra jak trafnie';

  @override
  String get sureAndWrong => 'Pewnie, i błędnie';

  @override
  String get worthGoingBackTo =>
      'Te, do których warto wrócić. Pomylić się w czymś, czego byłeś pewien, to jedyny tani sposób, by odkryć, w co naprawdę wierzysz.';

  @override
  String get whereThisIsGoing => 'Dokąd to zmierza';

  @override
  String ofNRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'z $n trafnych',
      many: 'z $n trafnych',
      few: 'z $n trafnych',
      one: 'z $n trafnej',
    );
    return '$_temp0';
  }

  @override
  String get sayHowSureOnMore =>
      'Powiedz przy kilku kolejnych, jak bardzo jesteś pewien, a aplikacja powie ci, ile ta pewność jest warta.';

  @override
  String confidenceOff(int gap) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap punktu',
      many: '$gap punktów',
      few: '$gap punkty',
      one: '$gap punkt',
    );
    return 'Twoja pewność była o $_temp0 od tego, co naprawdę wiedziałeś.';
  }

  @override
  String confidenceClosing(int gap, int before) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap punktu',
      many: '$gap punktów',
      few: '$gap punkty',
      one: '$gap punkt',
    );
    return 'Twoja pewność rozminęła się o $_temp0, wobec $before w zeszłym tygodniu. Luka się domyka.';
  }

  @override
  String confidenceOpened(int gap, int before) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap punktu',
      many: '$gap punktów',
      few: '$gap punkty',
      one: '$gap punkt',
    );
    return 'Twoja pewność rozminęła się o $_temp0, wobec $before w zeszłym tygodniu. Luka się otworzyła.';
  }

  @override
  String nextRung(String name) {
    return 'Następnie: $name';
  }

  @override
  String youSaidPercentSure(int n) {
    return 'Powiedziałeś $n% pewności';
  }

  @override
  String rungName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Dzień pierwszy',
      'reading': 'Czytanie',
      'answering': 'Odpowiadanie',
      'saying_how_sure': 'Nazywanie pewności',
      'calibrated': 'Skalibrowany',
      'holding': 'Utrzymywanie',
      'sharp': 'Bystry',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String rungClaim(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Każdy zaczyna tutaj.',
      'reading': 'Nawyk się zaczął.',
      'answering': 'Deklarujesz się, zanim odwrócisz kartę.',
      'saying_how_sure': 'Nadajesz liczbę temu, co myślisz, że wiesz.',
      'calibrated': 'To, co mówisz, że wiesz, wiesz.',
      'holding': 'Zostaje z tobą tygodnie później.',
      'sharp': 'Pewny, gdy trzeba, i trafny, gdy jesteś.',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String stepRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jeszcze $n karty do przeczytania',
      many: 'jeszcze $n kart do przeczytania',
      few: 'jeszcze $n karty do przeczytania',
      one: 'jeszcze $n karta do przeczytania',
    );
    return '$_temp0';
  }

  @override
  String stepAnswer(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jeszcze $n karty do odpowiedzi',
      many: 'jeszcze $n kart do odpowiedzi',
      few: 'jeszcze $n karty do odpowiedzi',
      one: 'jeszcze $n karta do odpowiedzi',
    );
    return '$_temp0';
  }

  @override
  String stepJudge(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jeszcze $n odpowiedzi z twoją pewnością',
      many: 'jeszcze $n odpowiedzi z twoją pewnością',
      few: 'jeszcze $n odpowiedzi z twoją pewnością',
      one: 'jeszcze $n odpowiedź z twoją pewnością',
    );
    return '$_temp0';
  }

  @override
  String stepHold(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jeszcze $n karty do utrzymania',
      many: 'jeszcze $n kart do utrzymania',
      few: 'jeszcze $n karty do utrzymania',
      one: 'jeszcze $n karta do utrzymania',
    );
    return '$_temp0';
  }

  @override
  String stepGap(int gap, int target) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap punktu',
      many: '$gap punktów',
      few: '$gap punkty',
      one: '$gap punkt',
    );
    return 'twoja pewność rozmija się o $_temp0 — wystarczy $target';
  }

  @override
  String stepBeforeJudged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jeszcze $n odpowiedzi, zanim aplikacja oceni twoją pewność',
      many: 'jeszcze $n odpowiedzi, zanim aplikacja oceni twoją pewność',
      few: 'jeszcze $n odpowiedzi, zanim aplikacja oceni twoją pewność',
      one: 'jeszcze $n odpowiedź, zanim aplikacja oceni twoją pewność',
    );
    return '$_temp0';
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
      'curiosity': 'Ciekawość',
      'observation': 'Spostrzegawczość',
      'method': 'Metoda',
      'judgement': 'Osąd',
      'insight': 'Wgląd',
      'discernment': 'Rozeznanie',
      'acumen': 'Przenikliwość',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get levelUpTitle => 'Nowy poziom';

  @override
  String levelUpGain(String skill, String n) {
    return 'Twój największy wzrost w tym tygodniu: $skill, $n';
  }

  @override
  String levelUpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Na razie $n odpowiedzi.',
      many: 'Na razie $n odpowiedzi.',
      few: 'Na razie $n odpowiedzi.',
      one: 'Na razie jedna odpowiedź.',
    );
    return '$_temp0';
  }

  @override
  String get levelLabel => 'Poziom';

  @override
  String levelPointsTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punktu do poziomu $level',
      many: '$n punktów do poziomu $level',
      few: '$n punkty do poziomu $level',
      one: '1 punkt do poziomu $level',
    );
    return '$_temp0';
  }

  @override
  String levelAnswersTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n odpowiedzi do poziomu $level',
      many: '$n odpowiedzi do poziomu $level',
      few: '$n odpowiedzi do poziomu $level',
      one: '1 odpowiedź do poziomu $level',
    );
    return '$_temp0';
  }

  @override
  String get levelTop => 'Najwyższy poziom';

  @override
  String get levelShareTitle => 'Udostępnij swój poziom';

  @override
  String get signOutQuestion => 'Wylogować się?';

  @override
  String get signOutBody =>
      'Twoja seria, zachowane karty i historia zostają na koncie. To usuwa je z tego urządzenia.';

  @override
  String get deleteAccount => 'Usuń konto';

  @override
  String get deletingAccount => 'Usuwanie konta…';

  @override
  String get deleteAccountQuestion => 'Usunąć konto?';

  @override
  String deleteAccountBody(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'subskrypcją zarządzasz w ustawieniach App Store.',
      'google': 'subskrypcją zarządzasz w Google Play, w sekcji Płatności i subskrypcje.',
      'other': 'subskrypcją zarządzasz w sklepie, w którym ją kupiono.',
    });
    return 'Twoje konto i jego kopia zapasowa zostaną usunięte na zawsze, a to urządzenie zacznie od początku. Nie anuluje to Astute+: $_temp0';
  }

  @override
  String get deleteAccountConfirm => 'Usuń na zawsze';

  @override
  String get accountDeleted => 'Twoje konto zostało usunięte.';

  @override
  String get couldNotDeleteAccount =>
      'Nie udało się usunąć konta. Spróbuj ponownie za chwilę.';

  @override
  String get signOut => 'Wyloguj się';

  @override
  String get signedInRecordOnAccount =>
      'Zalogowano. Twoja seria i historia są teraz na koncie.';

  @override
  String couldNotSignInWith(String label) {
    return 'Nie udało się zalogować przez $label.';
  }

  @override
  String get signInNotAvailableBuild =>
      'Logowanie nie jest dostępne w tej wersji.';

  @override
  String get startOverQuestion => 'Zacząć od nowa?';

  @override
  String get startOverBody =>
      'Usuwa wszystko z tego urządzenia — serię, zachowane karty, odpowiedzi, historię ocen, tematy i plan — i otwiera wprowadzenie od nowa.';

  @override
  String get wipeIt => 'Usuń';

  @override
  String get yourRecord => 'Twoja historia';

  @override
  String get profileTodayFive => 'Dzisiejsza piątka';

  @override
  String profileTodayOf(int read, int of) {
    return '$read z $of';
  }

  @override
  String profileTodayToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n do przeczytania',
      many: '$n do przeczytania',
      few: '$n do przeczytania',
      one: '$n do przeczytania',
    );
    return '$_temp0';
  }

  @override
  String get profileJourneyScores =>
      'Wszystkie twoje wyniki, tydzień po tygodniu';

  @override
  String profileInARowLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dni z rzędu',
      many: 'dni z rzędu',
      few: 'dni z rzędu',
      one: 'dzień z rzędu',
    );
    return '$_temp0';
  }

  @override
  String get profileWeekTitle => 'Ostatnie 7 dni';

  @override
  String profileWeekPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'punktu',
      many: 'punktów',
      few: 'punkty',
      one: 'punkt',
    );
    return '$_temp0';
  }

  @override
  String get appearance => 'Wygląd';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get yourTopics => 'Twoje tematy';

  @override
  String get edit => 'Edytuj';

  @override
  String get howWellYouKnowYourself => 'Jak dobrze znasz siebie';

  @override
  String get journeyButtonLine =>
      'Twój poziom, ruchy, które wciąż ci umykają, twój tydzień w pytaniach';

  @override
  String get isTheGapClosing => 'Czy luka się domyka?';

  @override
  String get movesYouKeepMissing => 'Ruchy, które wciąż ci umykają';

  @override
  String get dailyNudge => 'Codzienne przypomnienie';

  @override
  String everyDayAt(String time) {
    return 'Codziennie o $time';
  }

  @override
  String get yourFivePillsBeforeCoffee => 'Twoje 5 kart, przed pierwszą kawą.';

  @override
  String get browserOnlySpeaksOpen =>
      'Przeglądarka mówi tylko wtedy, gdy jest otwarta, więc to wymaga wersji na telefon.';

  @override
  String get nudgeOff => 'Przypomnienie wyłączone.';

  @override
  String nudgeOnEveryDayAt(String time) {
    return 'Przypomnienie włączone, codziennie o $time.';
  }

  @override
  String get nudgeOnSystemSaidNo =>
      'Przypomnienie włączone, ale system odmówił. Włącz powiadomienia dla Astute w ustawieniach.';

  @override
  String get nudgeOnNeedsPhone =>
      'Przypomnienie włączone. Dostarczenie wymaga wersji na telefon.';

  @override
  String savedN(int n) {
    return 'Zachowane · $n';
  }

  @override
  String get yourCards => 'Twoje karty';

  @override
  String get emptyLikedHint => 'Przytrzymaj kartę, która ci się podoba';

  @override
  String get emptySavedHint => 'Dotknij zakładki na karcie';

  @override
  String get lastSevenDays => 'Ostatnie 7 dni';

  @override
  String get accountSection => 'Konto';

  @override
  String get aboutSection => 'Informacje';

  @override
  String get manageSubscription => 'Zarządzaj subskrypcją';

  @override
  String get howPillsAreWritten => 'Jak piszemy karty';

  @override
  String get howTitle => 'Każdą kartę tutaj pisze model AI.';

  @override
  String get howIntro =>
      'Wolimy powiedzieć to od razu, niż żebyś sam to odkrył. Oto jak karta do ciebie trafia.';

  @override
  String get howStep1Title => 'Napisana z pomocą AI';

  @override
  String get howStep1Line =>
      'Każda karta powstaje według jednego zadania: pytanie warte zadania, odpowiedź, która mówi dlaczego, i jeden ruch do ponownego użycia.';

  @override
  String get howStep2Title => 'Ze źródłami, potem czytana przez krytyka';

  @override
  String get howStep2Line =>
      'Każda karta podaje, skąd pochodzą jej fakty, a trzy na cztery prowadzą jednym dotknięciem do oryginału, więc możesz to sprawdzić samodzielnie. Większość czyta drugi model w roli krytyka, a to, czego nie potwierdzi, trafia na listę, którą sprawdza człowiek. Ta lista nie jest jeszcze pusta.';

  @override
  String get howStep3Title => 'Pięć, rozdawanych co rano';

  @override
  String get howStep3Line =>
      'Z tematów, które wybrałeś, karty, których jeszcze nie czytałeś. Ta, na którą odpowiedziałeś dobrze, wraca później, żeby sprawdzić, czy została w pamięci.';

  @override
  String get howStep4Title => 'Czytelnicy pilnują uczciwości';

  @override
  String get howStep4Line =>
      'Gdy wystarczająco wielu czytelników uzna kartę za błędną, przestaje być rozdawana, dopóki nie sprawdzi jej człowiek.';

  @override
  String get howReportTitle => 'Znalazłeś błąd?';

  @override
  String get howReportLine =>
      'Dotknij flagi obok źródła karty, aby ją zgłosić.';

  @override
  String get howFoot =>
      'Czytamy każde zgłoszenie i wolimy poprawić kartę, niż jej bronić.';

  @override
  String get howCoverCredit => 'Okładki książek z Open Library, © ich wydawcy.';

  @override
  String get signingIn => 'Logowanie…';

  @override
  String get signInWithApple => 'Zaloguj się przez Apple';

  @override
  String get signInWithGoogle => 'Zaloguj się przez Google';

  @override
  String acrossNAnswersHowSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'W $n odpowiedziach powiedziałeś, jak bardzo jesteś pewien. Oto, co z tego wyszło.',
      many:
          'W $n odpowiedziach powiedziałeś, jak bardzo jesteś pewien. Oto, co z tego wyszło.',
      few:
          'W $n odpowiedziach powiedziałeś, jak bardzo jesteś pewien. Oto, co z tego wyszło.',
      one:
          'W $n odpowiedzi powiedziałeś, jak bardzo jesteś pewien. Oto, co z tego wyszło.',
    );
    return '$_temp0';
  }

  @override
  String get perfectlyCalibratedLine =>
      'Idealnie skalibrowana osoba ma rację w 70% przypadków, gdy mówi 70%.';

  @override
  String get notEnoughAnswersYet => 'Jeszcze za mało odpowiedzi';

  @override
  String get confidenceMatchesAccuracy =>
      'Twoja pewność zgadza się z trafnością';

  @override
  String overconfidentBy(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punktu',
      many: '$points punktów',
      few: '$points punkty',
      one: '$points punkt',
    );
    return 'Jesteś zbyt pewny o $_temp0';
  }

  @override
  String underconfidentBy(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punktu',
      many: '$points punktów',
      few: '$points punkty',
      one: '$points punkt',
    );
    return 'Jesteś zbyt niepewny o $_temp0';
  }

  @override
  String saidPercent(int n) {
    return 'Powiedziano $n%';
  }

  @override
  String rightPercentOf(int pct, int right, int count) {
    return 'trafnie $pct% ($right z $count)';
  }

  @override
  String moreOfThisToCome(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jeszcze $n kontekstów przed tobą',
      many: 'jeszcze $n kontekstów przed tobą',
      few: 'jeszcze $n konteksty przed tobą',
      one: 'jeszcze 1 kontekst przed tobą',
    );
    return '$_temp0';
  }

  @override
  String get seeEveryPrincipleWithPlus => 'Zobacz każdą zasadę z Astute plus';

  @override
  String moreBeingTracked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jeszcze $n śledzonych',
      many: 'jeszcze $n śledzonych',
      few: 'jeszcze $n śledzone',
      one: 'jeszcze 1 śledzona',
    );
    return '$_temp0';
  }

  @override
  String get shareMyRecord => 'Udostępnij moją historię';

  @override
  String lastCallsAgainstFirst(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Twoje ostatnie $n oceny, kontra pierwsze $n',
      many: 'Twoje ostatnie $n ocen, kontra pierwsze $n',
      few: 'Twoje ostatnie $n oceny, kontra pierwsze $n',
      one: 'Twoja ostatnia $n ocena, kontra pierwsza $n',
    );
    return '$_temp0';
  }

  @override
  String closedByPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punktu',
      many: '$n punktów',
      few: '$n punkty',
      one: '$n punkt',
    );
    return 'Domknięta o $_temp0';
  }

  @override
  String openedByPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punktu',
      many: '$n punktów',
      few: '$n punkty',
      one: '$n punkt',
    );
    return 'Otwarta o $_temp0';
  }

  @override
  String get holdingSteady => 'Bez zmian';

  @override
  String get measurementRunningPlus =>
      'Pomiar trwa. Astute+ pokazuje ci, w którą stronę zmierza.';

  @override
  String firstN(int n) {
    return 'Pierwsze $n';
  }

  @override
  String lastN(int n) {
    return 'Ostatnie $n';
  }

  @override
  String get trackingMoreClosely =>
      'Twoja pewność podąża za trafnością bliżej niż wcześniej.';

  @override
  String get distanceHasGrown =>
      'Dystans urósł. Warto zwolnić, zanim się zadeklarujesz.';

  @override
  String get noRealMovementYet =>
      'Jeszcze bez prawdziwego ruchu. To trwa tygodnie, nie dni.';

  @override
  String get seeWhichWay => 'ZOBACZ, W KTÓRĄ STRONĘ';

  @override
  String get spotOn => 'w punkt';

  @override
  String pointsOver(int n) {
    return '$n za dużo';
  }

  @override
  String pointsUnder(int n) {
    return '$n za mało';
  }

  @override
  String get plusNameCaps => 'ASTUTE+';

  @override
  String trialDaysFree(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return '$_temp0 za darmo';
  }

  @override
  String get seeThePlans => 'Zobacz plany';

  @override
  String get recordStartsToday => 'Twoja historia zaczyna się dziś.';

  @override
  String dayWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dni',
      many: 'dni',
      few: 'dni',
      one: 'dzień',
    );
    return '$_temp0';
  }

  @override
  String pillReadWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'kart przeczytanych',
      many: 'kart przeczytanych',
      few: 'karty przeczytane',
      one: 'karta przeczytana',
    );
    return '$_temp0';
  }

  @override
  String nPillsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kart przeczytanych',
      many: '$n kart przeczytanych',
      few: '$n karty przeczytane',
      one: '1 karta przeczytana',
    );
    return '$_temp0';
  }

  @override
  String nWeeksKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tygodni zaliczonych',
      many: '$n tygodni zaliczonych',
      few: '$n tygodnie zaliczone',
      one: '1 tydzień zaliczony',
    );
    return '$_temp0';
  }

  @override
  String nComingBack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wracają',
      many: '$n wraca',
      few: '$n wracają',
      one: '$n wraca',
    );
    return '$_temp0';
  }

  @override
  String nFreezesInHand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n zamrożeń w zapasie',
      many: '$n zamrożeń w zapasie',
      few: '$n zamrożenia w zapasie',
      one: '1 zamrożenie w zapasie',
    );
    return '$_temp0';
  }

  @override
  String get freePlan => 'Plan darmowy';

  @override
  String get welcomeBack => 'Witaj z powrotem';

  @override
  String get comebackTitle => 'Dobrze cię znowu widzieć.';

  @override
  String get comebackStillYours => 'Wciąż twoje';

  @override
  String bestStreakStillRecord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dni to',
      many: '$n dni to',
      few: '$n dni to',
      one: 'Jeden dzień to',
    );
    return '$_temp0 wciąż twój rekord. Przeczytaj dzisiejszą piątkę, a licznik ruszy znów od jednego.';
  }

  @override
  String stillMostKeptTopic(String topic) {
    return '$topic to wciąż temat, który zachowujesz najczęściej';
  }

  @override
  String cardsDueBackToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kart, które trafiłeś, wraca dziś',
      many: '$n kart, które trafiłeś, wraca dziś',
      few: '$n karty, które trafiłeś, wracają dziś',
      one: '1 karta, którą trafiłeś, wraca dziś',
    );
    return '$_temp0';
  }

  @override
  String get startAgainWithTodaysFive => 'Zacznij od nowa z dzisiejszą piątką';

  @override
  String moveMyReminderTo(String time) {
    return 'Przesuń przypomnienie na $time';
  }

  @override
  String dailyNudgeMovedTo(String time) {
    return 'Codzienne przypomnienie przesunięte na $time.';
  }

  @override
  String get reminderAskTitle => 'O której mamy ci przypominać?';

  @override
  String get reminderAskLine =>
      'Jedno powiadomienie dziennie, z pytaniem z twoich kart.';

  @override
  String get reminderAskTrialLine =>
      'Przypomnimy ci dwa dni przed końcem okresu próbnego.';

  @override
  String get reminderAskMorning => 'Rano';

  @override
  String get reminderAskLunch => 'W południe';

  @override
  String get reminderAskEvening => 'Wieczorem';

  @override
  String get reminderAskOther => 'Inna godzina';

  @override
  String get reminderAskPick => 'Ty wybierasz';

  @override
  String get reminderAskUsual => 'Kiedy zwykle czytasz';

  @override
  String get reminderAskYes => 'Przypominaj mi';

  @override
  String get reminderAskNotNow => 'Nie teraz';

  @override
  String get placeAskTitle => 'Karty o miejscu, w którym mieszkasz';

  @override
  String get placeAskLine =>
      'Od czasu do czasu Astute da ci kartę o miejscu, w którym mieszkasz — o jego historii, nauce i niespodziankach.';

  @override
  String get placeOnlyCity =>
      'Zapisujemy tylko twoje miasto, nigdy dokładną lokalizację.';

  @override
  String get placeAskPreviewLine => 'W pobliżu · Modena';

  @override
  String get placeAskPreviewQuestion => 'Ghirlandina jest pochylona. O ile?';

  @override
  String get placeAskYes => 'Użyj mojej lokalizacji';

  @override
  String get placeAskNotNow => 'Nie teraz';

  @override
  String get placeRowTitle => 'Gdzie mieszkasz';

  @override
  String get placeRowOff => 'Wyłączone';

  @override
  String get placeRowOffLine =>
      'Włącz, aby dostawać karty o miejscu, w którym mieszkasz.';

  @override
  String get placeSwitchOn => 'Włącz';

  @override
  String get placeUseNow => 'Użyj teraz mojej lokalizacji';

  @override
  String get placeRemove => 'Usuń';

  @override
  String placeSetTo(String place) {
    return 'Gdzie mieszkasz: $place';
  }

  @override
  String get placeRemoved =>
      'Usunięto. Astute nie przechowuje już, gdzie mieszkasz.';

  @override
  String get placeNotFound =>
      'Nie udało się teraz ustalić, gdzie jesteś. Astute spróbuje ponownie innego dnia.';

  @override
  String get placeDeniedNote =>
      'Nie ma sprawy. Możesz to włączyć w Profilu, kiedy zechcesz.';

  @override
  String get placeServicesOff =>
      'Lokalizacja jest wyłączona w tym telefonie. Włącz ją w ustawieniach i spróbuj ponownie.';

  @override
  String get placeNotHere => 'To urządzenie nie może określić, gdzie jesteś.';

  @override
  String get notifSettingsTitle => 'Powiadomienia wyłączone dla Astute';

  @override
  String get notifSettingsBody =>
      'Telefon pyta tylko raz. Zezwól na powiadomienia w ustawieniach, a twoja piątka przyjdzie codziennie.';

  @override
  String get placeSettingsTitle => 'Lokalizacja wyłączona dla Astute';

  @override
  String get placeSettingsBody =>
      'Aby dostawać karty o miejscu, w którym mieszkasz, zezwól w ustawieniach, by Astute używało lokalizacji. Zapisujemy tylko twoje miasto.';

  @override
  String get placeSettingsOpen => 'Otwórz ustawienia';

  @override
  String trialWarningTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Twój okres próbny Astute+ kończy się za $days dni.',
      many: 'Twój okres próbny Astute+ kończy się za $days dni.',
      few: 'Twój okres próbny Astute+ kończy się za $days dni.',
      one: 'Twój okres próbny Astute+ kończy się jutro.',
      zero: 'Twój okres próbny Astute+ kończy się dzisiaj.',
    );
    return '$_temp0';
  }

  @override
  String trialWarningBody(String date, String price, String path) {
    return '$date zaczyna się twój rok subskrypcji za $price. Żeby kontynuować, nie musisz nic robić. Żeby zrezygnować: $path.';
  }

  @override
  String trialEndsNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Okres próbny kończy się za $days dni',
      many: 'Okres próbny kończy się za $days dni',
      few: 'Okres próbny kończy się za $days dni',
      one: 'Okres próbny kończy się jutro',
      zero: 'Okres próbny kończy się dzisiaj',
    );
    return '$_temp0';
  }

  @override
  String get trialNoticeManage => 'Zarządzaj';

  @override
  String subjectsInTheMix(int n, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total tematu',
      many: '$total tematów',
      few: '$total tematów',
      one: '$total tematu',
    );
    return '$n z $_temp0 w miksie';
  }

  @override
  String get mixLeaveOut => 'Pomiń';

  @override
  String get mixPutBack => 'Przywróć';

  @override
  String get lovesTitle => 'Wybierz trzy ulubione';

  @override
  String get lovesLine => 'Zmienisz je w każdej chwili w Profilu.';

  @override
  String lovesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n z 3',
      zero: 'Stuknij najwyżej trzy',
    );
    return '$_temp0';
  }

  @override
  String get skipsTitle => 'Chcesz coś pominąć?';

  @override
  String skipsFull(int n) {
    return 'Najwyżej $n: dotknij, aby przywrócić.';
  }

  @override
  String get lovesFull => 'Najwyżej trzy: stuknij jeden, żeby go odznaczyć.';

  @override
  String get lovesProfileTitle => 'Ulubione tematy';

  @override
  String get lovesProfileNone =>
      'Jeszcze żadnych. Wybierz do trzech, a będą wracać częściej.';

  @override
  String get lovesEditLine =>
      'Najwyżej trzy. Częściej trafiają do twojej piątki.';

  @override
  String get next => 'Dalej';

  @override
  String get whatShouldWeTalkAbout => 'O czym rozmawiamy?';

  @override
  String get fivePillsADayPick =>
      'Pięć kart dziennie, co rano nowe. Wybierz tematy do miksu — możesz je później zmienić.';

  @override
  String startWithNTopics(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Zacznij z $n tematu',
      many: 'Zacznij z $n tematami',
      few: 'Zacznij z $n tematami',
      one: 'Zacznij z $n tematem',
    );
    return '$_temp0';
  }

  @override
  String saveNTopics(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Zapisz $n tematu',
      many: 'Zapisz $n tematów',
      few: 'Zapisz $n tematy',
      one: 'Zapisz $n temat',
    );
    return '$_temp0';
  }

  @override
  String pickAtLeastN(int n) {
    return 'Wybierz co najmniej $n';
  }

  @override
  String get swipeToSeeMore => 'Przesuń, by zobaczyć więcej';

  @override
  String get introFiveTitle => 'Pięć kart dziennie';

  @override
  String get introFiveLine =>
      'Odpowiadasz, mówisz, jak bardzo jesteś pewien, i sprawdzasz, czy miałeś rację.';

  @override
  String get introSureTitle => 'Oceń swoją pewność';

  @override
  String get introSureLine =>
      'Astute pokaże ci, jak często masz rację przy takiej pewności.';

  @override
  String get introSourceTitle => 'Każda karta podaje źródło';

  @override
  String get introSourceLine =>
      'Karty są pisane z pomocą AI. Oto jak je sprawdzamy.';

  @override
  String get tagline =>
      'Zrozum, dlaczego jest tak, a nie inaczej, i na ile ufać temu, co wiesz';

  @override
  String get continueWithApple => 'Kontynuuj z Apple';

  @override
  String get continueWithGoogle => 'Kontynuuj z Google';

  @override
  String get startReading => 'Zacznij';

  @override
  String get haveAnAccount => 'Masz już konto?';

  @override
  String get signInLink => 'Zaloguj się';

  @override
  String get signInWelcomeTitle => 'Witaj ponownie';

  @override
  String get signInWelcomeLine =>
      'Zaloguj się, a twoja seria, zachowane karty i historia wrócą razem z tobą.';

  @override
  String get keepStreakOnNewPhone => 'Zabierz serię na nowy telefon';

  @override
  String get keepStreakTitle => 'Nie trać swojej serii';

  @override
  String get keepStreakLine =>
      'Zaloguj się, a nowy telefon zacznie tam, gdzie skończył ten: twoja seria, zachowane karty, twoja historia.';

  @override
  String get signInNotNow => 'Nie teraz';

  @override
  String subjectName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'thinking': 'Myślenie',
      'science': 'Nauka',
      'maths': 'Matematyka',
      'space': 'Kosmos',
      'psychology': 'Psychologia',
      'economics': 'Ekonomia',
      'technology': 'Technologia',
      'history': 'Historia',
      'human_body': 'Ciało',
      'philosophy': 'Filozofia',
      'pop_culture': 'Popkultura',
      'nature': 'Przyroda',
      'language': 'Język',
      'weird_facts': 'Ciekawostki',
      'sport': 'Sport',
      'cinema': 'Kino',
      'music': 'Muzyka',
      'art': 'Sztuka',
      'medicine': 'Medycyna',
      'food': 'Jedzenie',
      'life': 'Życie',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get cardsInEnglishNote =>
      'Karty są na razie po angielsku; aplikacja mówi w twoim języku.';

  @override
  String termsLine(String terms, String privacy) {
    return 'Kontynuując, akceptujesz $terms i $privacy';
  }

  @override
  String get termsLineTerms => 'Warunki korzystania';

  @override
  String get termsLinePrivacy => 'Politykę prywatności';

  @override
  String get skip => 'Pomiń';

  @override
  String get barMoveCaps => 'DO ZAPAMIĘTANIA';

  @override
  String get widgetFootPlain => 'Pięć kart, dwie minuty.';

  @override
  String widgetFootStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Seria: $n dni',
      many: 'Seria: $n dni',
      few: 'Seria: $n dni',
      one: 'Seria: 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String get widgetFootDone => 'Na dziś gotowe';

  @override
  String get widgetStreakStart =>
      'Przeczytaj dzisiejszą piątkę, by zacząć serię.';

  @override
  String get widgetFiveTitle => 'Dzisiejsza piątka';

  @override
  String widgetFiveRead(int n) {
    return 'Przeczytane: $n z 5';
  }

  @override
  String get widgetFiveDone => 'Wszystkie pięć przeczytane';

  @override
  String get widgetFiveWaiting => 'Czeka nowa piątka';

  @override
  String get widgetShelfTitle => 'Odkrywaj';

  @override
  String get widgetShelfFrom => 'Z sekcji Odkrywaj';

  @override
  String get dayStreakCaps => 'DNI SERII';

  @override
  String sourceLabel(String source) {
    return 'Źródło · $source';
  }

  @override
  String sourceLabelKind(String kind, String source) {
    return '$kind · $source';
  }

  @override
  String deeperFootLabel(String source) {
    return 'Zgłęb temat. Źródło: $source';
  }

  @override
  String get sourceKindPaper => 'Badanie';

  @override
  String get sourceKindBook => 'Książka';

  @override
  String get sourceKindInstitution => 'Instytucja';

  @override
  String get sourceKindDocument => 'Dokument';

  @override
  String get sourceKindData => 'Dane';

  @override
  String get sourceKindReference => 'Kompendium';

  @override
  String get sourceKindNews => 'Gazeta';

  @override
  String get sourceKindCompany => 'Źródło firmowe';

  @override
  String get sourceKindStandard => 'Norma';

  @override
  String get sourceKindArithmetic => 'Obliczenie';

  @override
  String get plusIsActive => 'ASTUTE+ JEST AKTYWNY';

  @override
  String tryFreeThen(int days, String price, String suffix) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return '$_temp0 gratis, potem $price$suffix';
  }

  @override
  String subscribeFor(String price, String suffix) {
    return 'Subskrybuj za $price$suffix';
  }

  @override
  String get paywallRecordTitle => 'Sprawdź, ile naprawdę wiesz.';

  @override
  String get paywallRecordMark => 'naprawdę';

  @override
  String get paywallRecordLine =>
      'Twoja pewność a to, jak często masz rację, tydzień po tygodniu.';

  @override
  String paywallRecordOver(int sure, int right) {
    return 'Mówisz, że masz $sure% pewności. Racja: $right%. Astute+ pokazuje, czy różnica maleje.';
  }

  @override
  String paywallRecordUnder(int sure, int right) {
    return 'Mówisz, że masz $sure% pewności. Racja: $right%. Wiesz więcej, niż myślisz.';
  }

  @override
  String paywallRecordEven(int sure, int right) {
    return 'Mówisz, że masz $sure% pewności. Racja: $right%, prawie równo. Astute+ pokazuje, czy tak zostanie.';
  }

  @override
  String get paywallOutcomeTitle => 'Nie daj się nikomu nabrać.';

  @override
  String get paywallOutcomeMark => 'nabrać.';

  @override
  String get paywallOutcomeLine =>
      'Pięć wybranych dla ciebie. Te z błędem wracają.';

  @override
  String get paywallFiveTitle => 'Wszystkie pięć, twoje.';

  @override
  String get paywallFiveMark => 'twoje.';

  @override
  String get paywallReadTitle => 'Twoje karty, dzień po dniu.';

  @override
  String get paywallReadMark => 'dzień po dniu.';

  @override
  String get paywallReadLine =>
      'Za darmo ostatnie siedem dni. Z Astute+ wszystkie.';

  @override
  String get perkGapTitle => 'Różnica, tydzień po tygodniu';

  @override
  String get perkGapLine =>
      'Twoja podróż, tydzień po tygodniu: jak pewnie kontra jak trafnie, i ruchy, które wciąż ci umykają.';

  @override
  String get perkOwnFiveTitle => 'Wszystkie pięć wybrane dla ciebie';

  @override
  String get perkOwnFiveLine =>
      'Codziennie, na twoim poziomie, a te, w których się mylisz, wracają.';

  @override
  String get perkReadTitle => 'Każdy przeczytany dzień';

  @override
  String get perkReadLine =>
      'Twoje ostatnie dni, każdy z pięcioma kartami, gotowe do ponownego otwarcia.';

  @override
  String get perkAskTitle => 'Asystent AI do każdej karty, po polsku';

  @override
  String get perkAskLine => 'Potem sprawdza cię na nowym przykładzie.';

  @override
  String get perkCoachTitle => 'Notatka o tobie, co tydzień';

  @override
  String get perkCoachLine =>
      'Ty prosisz, AI pisze: gdzie się mylisz i co ćwiczyć.';

  @override
  String get threeTitle => 'Dzisiejsza trójka';

  @override
  String threeStep(int n, int total) {
    return '$n z $total';
  }

  @override
  String get threeSame => 'Dziś te same trzy dla wszystkich. Około minuty.';

  @override
  String threeYouSaid(String guess) {
    return 'Twoja odpowiedź: $guess.';
  }

  @override
  String threePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n punktu',
      many: '+$n punktów',
      few: '+$n punkty',
      one: '+1 punkt',
      zero: 'Brak punktów',
    );
    return '$_temp0';
  }

  @override
  String get threeNext => 'Dalej';

  @override
  String get threeSeeScore => 'Zobacz wynik';

  @override
  String get threeDone => 'Dzisiejsza trójka · gotowe';

  @override
  String get threeYou => 'Ty';

  @override
  String whyMissing(String move) {
    return 'Ruch, który często ci umyka: $move';
  }

  @override
  String whyMoveAgain(String move) {
    return '$move: wraca w nowym przypadku';
  }

  @override
  String get whyAgain => 'Wraca, by spojrzeć jeszcze raz';

  @override
  String whyGoal(String goal) {
    return 'Dla twojego celu: $goal';
  }

  @override
  String whyLiked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jak $n karty, które ci się podobały',
      many: 'Jak $n kart, które ci się podobały',
      few: 'Jak $n karty, które ci się podobały',
      one: 'Jak karta, która ci się podobała',
    );
    return '$_temp0';
  }

  @override
  String whyHard(String subject) {
    return 'Trudna: $subject to twoja mocna strona';
  }

  @override
  String whyLevel(String subject) {
    return 'Na twoim poziomie: $subject';
  }

  @override
  String whyGentle(String subject) {
    return 'Łatwe wejście: $subject';
  }

  @override
  String whyYourSubject(String subject) {
    return 'Twój temat: $subject';
  }

  @override
  String get whyRandom => 'Wylosowana z twoich tematów';

  @override
  String get whyTitle => 'Dlaczego ta karta';

  @override
  String whyTrains(String move) {
    return 'Ćwiczy: $move';
  }

  @override
  String whyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Spotkany $n razy.',
      many: 'Spotkany $n razy.',
      few: 'Spotkany $n razy.',
      one: 'Spotkany raz.',
    );
    return '$_temp0';
  }

  @override
  String whyRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Dobrze $n razy.',
      many: 'Dobrze $n razy.',
      few: 'Dobrze $n razy.',
      one: 'Dobrze raz.',
      zero: 'Jeszcze ani razu dobrze.',
    );
    return '$_temp0';
  }

  @override
  String whyLevelRow(String subject) {
    return 'Twój poziom: $subject';
  }

  @override
  String whyLevelWord(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'starting': 'Początki',
      'some': 'W drodze',
      'strong': 'Mocny poziom',
      'other': 'W drodze',
    });
    return '$_temp0';
  }

  @override
  String get whyLastMetRow => 'Ostatnio z tym ruchem';

  @override
  String whyDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dnia temu',
      many: '$n dni temu',
      few: '$n dni temu',
      one: 'Wczoraj',
      zero: 'Dziś',
    );
    return '$_temp0';
  }

  @override
  String get whyGoalRow => 'Twój cel';

  @override
  String get whyLikedRow => 'Podobne karty, które ci się podobały';

  @override
  String get whyRandomLine =>
      'W darmowym planie część każdego dnia jest losowana z wybranych przez ciebie tematów.';

  @override
  String get whyPlusLine =>
      'Z Astute+ wszystkie pięć jest wybieranych dla ciebie: na twoim poziomie, według twojego gustu, a ruchy, które ci umykają, wracają.';

  @override
  String get whyMakeMine => 'Wszystkie pięć dla mnie';

  @override
  String get whyMore => 'Więcej takich';

  @override
  String get whyMoreDone => 'Zapisane: więcej takich';

  @override
  String get whyLess => 'Mniej';

  @override
  String get whyTune => 'Dostosuj swój miks';

  @override
  String get searchTry => 'Spróbuj';

  @override
  String get searchByNeed => 'Według potrzeby';

  @override
  String get searchByKind => 'Według rodzaju';

  @override
  String kindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'play': 'Do zabawy',
      'quiz': 'Quizy',
      'estimate': 'Szacowanie',
      'debate': 'Debaty',
      'quick': 'Szybkie',
      'other': 'Karty',
    });
    return '$_temp0';
  }

  @override
  String kindCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n karty',
      many: '$n kart',
      few: '$n karty',
      one: '1 karta',
    );
    return '$_temp0';
  }

  @override
  String get areaUsefulFor => 'Przyda ci się';

  @override
  String areaPaths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kursu · po dziesięć kart',
      many: '$n kursów · po dziesięć kart',
      few: '$n kursy · po dziesięć kart',
      one: 'Jeden kurs · dziesięć kart',
    );
    return '$_temp0';
  }

  @override
  String get areaMoves => 'Ruchy, które tu ćwiczysz';

  @override
  String get areaMoreCards => 'Więcej kart na ten temat';

  @override
  String get pathKicker => 'Kurs';

  @override
  String pathMeta(String subject, int n, int minutes) {
    return '$subject · kart: $n · ok. $minutes min';
  }

  @override
  String pathPartOf(int part, int parts) {
    return 'Poziom $part z $parts';
  }

  @override
  String pathTrains(String moves) {
    return 'Ćwiczy: $moves';
  }

  @override
  String pathReadOf(int n, int total) {
    return 'Przeczytane: $n z $total';
  }

  @override
  String get pathFreeTag => 'Za darmo';

  @override
  String get pathStart => 'Zacznij kurs';

  @override
  String pathContinueAt(int n) {
    return 'Dalej · karta $n';
  }

  @override
  String get pathContinue => 'Dalej';

  @override
  String get notesTitle => 'Notatki';

  @override
  String get noteYours => 'Twoja notatka';

  @override
  String get noteAdd => 'Dodaj notatkę';

  @override
  String get noteEdit => 'Edytuj';

  @override
  String get noteSave => 'Zapisz';

  @override
  String get noteDelete => 'Usuń notatkę';

  @override
  String get noteHint => 'Co chcesz zapamiętać z tej karty?';

  @override
  String get notesEmpty =>
      'Nie masz jeszcze notatek. Otwórz zapisaną kartę i zapisz, co chcesz zapamiętać.';

  @override
  String get pathUnlock => 'Odblokuj wszystkie kursy';

  @override
  String get pathFreeLine => 'Pierwsze dwie karty każdego kursu są za darmo.';

  @override
  String pathNextPart(int n) {
    return 'Poziom $n: głębiej';
  }

  @override
  String pathDeeperLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jeszcze $n karty na ten sam temat, trudniejsze.',
      many: 'Jeszcze $n kart na ten sam temat, trudniejszych.',
      few: 'Jeszcze $n karty na ten sam temat, trudniejsze.',
      one: 'Jeszcze $n karta na ten sam temat, trudniejsza.',
    );
    return '$_temp0';
  }

  @override
  String get pathAgain => 'Przeczytaj jeszcze raz';

  @override
  String get subjectKicker => 'Temat';

  @override
  String subjectReadOf(int n, int total) {
    return 'Przeczytane karty: $n z $total';
  }

  @override
  String subjectRight(int right, int answered) {
    return 'Dobrze: $right z $answered odpowiedzi';
  }

  @override
  String subjectToNext(int n, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dobrej odpowiedzi do poziomu $level',
      many: '$n dobrych odpowiedzi do poziomu $level',
      few: '$n dobre odpowiedzi do poziomu $level',
      one: 'Jedna dobra odpowiedź do poziomu $level',
    );
    return '$_temp0';
  }

  @override
  String get subjectLevel => 'Poziom';

  @override
  String subjectInside(String subject) {
    return 'W środku: $subject';
  }

  @override
  String get journeySubjectsTap => 'Dotknij tematu, by otworzyć jego stronę.';

  @override
  String moveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Częstość bazowa',
      'survivorship': 'Ocalali',
      'regression': 'Regresja do średniej',
      'confirmation': 'Potwierdzenie',
      'anchoring': 'Kotwiczenie',
      'sampling': 'Próba',
      'confounding': 'Czynniki zakłócające',
      'counterfactual': 'W porównaniu z czym',
      'multipleComparisons': 'Wiele prób',
      'availability': 'Dostępność',
      'sunkCost': 'Koszty utopione',
      'conjunction': 'Koniunkcja',
      'conditional': 'Prawdopodobieństwo warunkowe',
      'independence': 'Niezależność',
      'coincidence': 'Zbiegi okoliczności',
      'exponential': 'Wzrost wykładniczy',
      'reflection': 'Szybka odpowiedź',
      'simpson': 'Sumy',
      'estimation': 'Szacowanie',
      'computation': 'Policz to',
      'other': 'Rozumowanie',
    });
    return '$_temp0';
  }

  @override
  String moveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate':
          'Dokładność testu to nie prawdopodobieństwo, że dotyczy ciebie',
      'survivorship': 'Dane, które masz, to dane, które przetrwały',
      'regression': 'Skrajności same wracają do średniej',
      'confirmation': 'Szukanie potwierdzenia to nie test',
      'anchoring': 'Pierwsza wypowiedziana liczba przesuwa wszystkie kolejne',
      'sampling': 'Kto trafia do próby, decyduje, co może ona powiedzieć',
      'confounding': 'Może coś innego powoduje jedno i drugie',
      'counterfactual': 'Zmiana nic nie znaczy bez porównania',
      'multipleComparisons': 'Sprawdź dość rzeczy, a coś przejdzie',
      'availability': 'Łatwe do wyobrażenia to nie to samo co częste',
      'sunkCost': 'Wydane to wydane: decydować można tylko o tym, co zostało',
      'conjunction':
          'Szczegóły czynią historię wiarygodniejszą i mniej prawdopodobną',
      'conditional': 'To, co wiesz, zmienia szanse',
      'independence': 'Przypadek nie ma pamięci',
      'coincidence': 'Rzadkie rzeczy są częste, gdy prób jest wiele',
      'exponential': 'Nikt nie ma intuicji do podwajania',
      'reflection': 'Odpowiedź, która przychodzi pierwsza, trzeba sprawdzić',
      'simpson': 'Całość może przechylać się tam, gdzie żadna część',
      'estimation':
          'Rozbij to, na co nie da się odpowiedzieć, na rzeczy do oszacowania',
      'computation': 'Zadanie, które naprawdę da się skończyć',
      'other': 'Rozumowanie',
    });
    return '$_temp0';
  }

  @override
  String get threeSend => 'Wyślij';

  @override
  String get threeWhy => 'Zobacz dlaczego';

  @override
  String threeYesterday(int score) {
    return 'Wczorajsza trójka: $score z 300.';
  }

  @override
  String get fiveTitle => 'Dzisiejsze wyzwanie';

  @override
  String get fiveSame =>
      'Dziś ta sama piątka dla wszystkich. Około dwóch minut.';

  @override
  String get fiveDone => 'Dzisiejsze wyzwanie · gotowe';

  @override
  String dailyOf(int max) {
    return 'z $max';
  }

  @override
  String dailyPickRight(String answer) {
    return 'Poprawna: $answer';
  }

  @override
  String dailyPickWrong(String answer) {
    return 'Nie do końca. Poprawna: $answer';
  }

  @override
  String dailyYourPick(String answer) {
    return 'Twoja: $answer';
  }

  @override
  String dailyBetter(int pct, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Lepiej niż $pct% z $n dzisiejszych graczy.',
      many: 'Lepiej niż $pct% z $n dzisiejszych graczy.',
      few: 'Lepiej niż $pct% z $n dzisiejszych graczy.',
      one: 'Lepiej niż $pct% z $n dzisiejszego gracza.',
    );
    return '$_temp0';
  }

  @override
  String dailyPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Na razie dziś zagrało $n graczy.',
      many: 'Na razie dziś zagrało $n graczy.',
      few: 'Na razie dziś zagrali $n gracze.',
      one: 'Na razie dziś zagrał 1 gracz.',
    );
    return '$_temp0';
  }

  @override
  String dailyFirst(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Wśród pierwszych $n graczy dzisiaj: wciąż za mało, by porównać.',
      many: 'Wśród pierwszych $n graczy dzisiaj: wciąż za mało, by porównać.',
      few: 'Wśród pierwszych $n graczy dzisiaj: wciąż za mało, by porównać.',
      one: 'Pierwszy gracz dzisiaj: wciąż za mało graczy, by porównać.',
    );
    return '$_temp0';
  }

  @override
  String get dailyCounting => 'Liczymy dzisiejszych graczy…';

  @override
  String dailyAverage(int right, int total, String avg) {
    return 'Dobrze: $right z $total. Na te pytania czytelnicy odpowiadają dobrze średnio $avg razy.';
  }

  @override
  String get dailyUncounted => 'Teraz nie da się policzyć dzisiejszych graczy.';

  @override
  String get dailyEach => 'Pytanie po pytaniu';

  @override
  String dailyItemRight(int pct) {
    return '$pct% dzisiejszych graczy odpowiedziało dobrze';
  }

  @override
  String dailyItemGuess(String guess) {
    return 'Średnia dzisiejszych szacunków: $guess';
  }

  @override
  String get dailyItemFew => 'Wciąż za mało odpowiedzi, by porównać';

  @override
  String fiveYesterday(int score) {
    return 'Wczorajsza piątka: $score z 500.';
  }

  @override
  String fiveShareHead(String date) {
    return 'Astute · Dzisiejsze wyzwanie · $date';
  }

  @override
  String fiveChallengeLine(int right) {
    return 'W dzisiejszej piątce Astute mam $right na 5. Pobijesz mnie?';
  }

  @override
  String get fiveChallengeAll =>
      'W dzisiejszej piątce Astute mam 5 na 5. Wyrównasz?';

  @override
  String get fiveChallengeInvite =>
      'Dzisiejsze wyzwanie w Astute. Ile z nich trafisz?';

  @override
  String threeShareHeadIn(String subject, String date) {
    return 'Astute · Dzisiejsza trójka · $subject · $date';
  }

  @override
  String dailyShareScore(int score, int max, int day) {
    return '$score z $max · dzień $day';
  }

  @override
  String dailyShareScoreAlone(int score, int max) {
    return '$score z $max';
  }

  @override
  String get skillsTitle => 'Czego się uczyć';

  @override
  String get skillsTitleMark => 'uczyć';

  @override
  String get skillsLine =>
      'Każda odpowiedź zmienia twój wynik. Karty ćwiczące to, co wybierzesz, mają jej znak.';

  @override
  String get skillsDone => 'Gotowe';

  @override
  String get skillsFocus => 'PRIORYTET';

  @override
  String get skillMarkKicker => 'TA KARTA ĆWICZY';

  @override
  String skillMarkLabel(String skill) {
    return 'Ćwiczy: $skill';
  }

  @override
  String get skillMarkBody =>
      'Jedna z umiejętności, na których się skupiasz. Każda odpowiedź na takiej karcie zmienia twój wynik w niej.';

  @override
  String get skillMarkOpen => 'Zobacz tę umiejętność';

  @override
  String get trainingTitle => 'Twój trening';

  @override
  String get trainingLine =>
      'Każda odpowiedź zmienia twój wynik, najbardziej trudna karta trafiona. Nie ma górnej granicy.';

  @override
  String get trainingOthers => 'Pozostałe';

  @override
  String get trainingEmpty =>
      'Wybierz, w czym chcesz być lepszy. Każda odpowiedź na karcie, która to ćwiczy, zmienia twój wynik, a karta ma jej znak.';

  @override
  String get trainingPick => 'Wybierz umiejętności';

  @override
  String trainingMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'i jeszcze $n',
      many: 'i jeszcze $n',
      few: 'i jeszcze $n',
      one: 'i jeszcze 1',
    );
    return '$_temp0';
  }

  @override
  String get aimTitle => 'Gdzie chcesz widzieć jaśniej?';

  @override
  String get aimLine =>
      'Wybierz jedno. Codziennie będą do tego karty, a zmienisz to, kiedy zechcesz.';

  @override
  String aimWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'W tym tygodniu $n karty do tego',
      many: 'W tym tygodniu $n kart do tego',
      few: 'W tym tygodniu $n karty do tego',
      one: 'W tym tygodniu 1 karta do tego',
      zero: 'W tym tygodniu brak kart do tego',
    );
    return '$_temp0';
  }

  @override
  String answersRightOf(int right, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right z $n poprawnie',
      one: '1 z $n poprawnie',
    );
    return '$_temp0';
  }

  @override
  String get aimOpen => 'Wszystko dla tego celu';

  @override
  String get aimPlus =>
      'Z Astute+: wszystkie kursy na ten temat i co tydzień notatka o tym, gdzie się mylisz.';

  @override
  String get aimNone =>
      'Wybierz, gdzie chcesz widzieć jaśniej: codziennie będą do tego karty.';

  @override
  String get aimPick => 'Wybierz cel';

  @override
  String get strengthsTitle => 'Twoje mocne strony';

  @override
  String get strengthsLine =>
      'Z twoich odpowiedzi, nie z wyboru: gdzie trafiasz najczęściej, a gdzie się mylisz.';

  @override
  String strengthsFew(String skills) {
    return 'Jeszcze za mało odpowiedzi: $skills.';
  }

  @override
  String strengthsPractice(String skill) {
    return 'Ćwicz: $skill';
  }

  @override
  String get strengthsBest => 'Twoja mocna strona';

  @override
  String get strengthsWeak => 'Gdzie mylisz się najczęściej';

  @override
  String get strengthsLocked =>
      'Gdzie mylisz się najczęściej i cała reszta – z Astute+.';

  @override
  String get strengthsEmpty =>
      'Jeszcze kilka odpowiedzi, a zobaczysz tu swoje mocne strony.';

  @override
  String get readTitle => 'Gdzie już widzisz jasno';

  @override
  String get readBlind => 'Twój martwy punkt';

  @override
  String get readLocked =>
      'Pięć kart na twój martwy punkt i cały profil – z Astute+.';

  @override
  String get readEmpty =>
      'Jeszcze kilka odpowiedzi, a zobaczysz tu, gdzie widzisz jasno, a gdzie nie.';

  @override
  String get readNoAim =>
      'Wybierz wyżej, gdzie chcesz widzieć jaśniej: twoje odpowiedzi pokażą, gdzie już tak jest.';

  @override
  String get readLine =>
      'Umiejętności, których wymaga ten cel, odczytane z twoich odpowiedzi: gdzie widzisz jasno i twój martwy punkt.';

  @override
  String get readOthers => 'Reszta twojego profilu';

  @override
  String get focusTitle => 'Priorytet tygodnia';

  @override
  String get focusFromGoal =>
      'Wybrany na podstawie twojego celu: co tydzień inna umiejętność.';

  @override
  String get focusFromMisses =>
      'Wybrany na podstawie twoich odpowiedzi: tam mylisz się najczęściej.';

  @override
  String get focusLine =>
      'Karty, które go ćwiczą, mają jego znak. W niedzielę: jak minął tydzień.';

  @override
  String focusLast(String skill) {
    return 'W zeszłym tygodniu: $skill';
  }

  @override
  String focusNext(String skill) {
    return 'Od poniedziałku: $skill';
  }

  @override
  String get focusResult => 'Jak minął tydzień';

  @override
  String get focusPlus =>
      'Z Astute+ priorytet wybierają twoje odpowiedzi: tam, gdzie mylisz się najczęściej.';

  @override
  String get focusMarkBody =>
      'W tym tygodniu ćwiczysz tę umiejętność: karty, które ją ćwiczą, mają ten znak. W niedzielę zobaczysz, jak poszło.';

  @override
  String focusShelf(String skill) {
    return 'Priorytet tygodnia: $skill';
  }

  @override
  String get focusShelfLine =>
      'Karty, które go ćwiczą, jeszcze nieprzeczytane.';

  @override
  String get focusOpen => 'Twój tydzień';

  @override
  String get scoreTitle => 'Wynik Astute';

  @override
  String scoreWeek(String n) {
    return '$n w tym tygodniu';
  }

  @override
  String get scoreStart => 'Zaczyna się od twojej pierwszej odpowiedzi.';

  @override
  String scoreMoveLabel(String name, String n) {
    return '$name: $n za tę odpowiedź';
  }

  @override
  String scoreAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'z $n odpowiedzi',
      many: 'z $n odpowiedzi',
      few: 'z $n odpowiedzi',
      one: 'z 1 odpowiedzi',
    );
    return '$_temp0';
  }

  @override
  String get videoKicker => 'Wideo';

  @override
  String get videoPlay => 'Odtwórz';

  @override
  String get videoPause => 'Pauza';

  @override
  String get videoWatchAgain => 'Obejrzyj ponownie';

  @override
  String get videoOffline =>
      'Film wymaga połączenia z internetem. Dotknij, by spróbować ponownie.';

  @override
  String get skillsRowTitle => 'Czego chcesz się nauczyć';

  @override
  String skillName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Krytyczne myślenie',
      'decisions': 'Lepsze decyzje',
      'money': 'Pieniądze i oszczędzanie',
      'numbers': 'Liczby i statystyka',
      'talk': 'Komunikacja',
      'persuade': 'Przekonywanie',
      'people': 'Rozumienie ludzi',
      'fakes': 'Rozpoznawanie fejków',
      'science': 'Myślenie naukowe',
      'focus': 'Koncentracja',
      'lead': 'Przywództwo',
      'culture': 'Wiedza ogólna',
      'other': '$key',
    });
    return '$_temp0';
  }

  @override
  String skillLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Odróżniać dobry argument od zwodniczego.',
      'decisions':
          'Wybierać według ryzyka i prawdopodobieństwa, nie przeczucia.',
      'money': 'Ceny, odsetki, promocje: dokąd idą twoje pieniądze.',
      'numbers': 'Czytać procenty i wykresy, nie dając się nabrać.',
      'talk': 'Być zrozumianym, w mowie i na piśmie.',
      'persuade': 'Przekonywać i zauważać, gdy ktoś przekonuje ciebie.',
      'people': 'Dlaczego ludzie robią to, co robią.',
      'fakes': 'Rozpoznawać fałszywe wiadomości, przerobione zdjęcia i rozdmuchane badania.',
      'science': 'Sprawdzać pomysł, zanim w niego uwierzysz.',
      'focus': 'Dłużej trzymać uwagę tam, gdzie się liczy.',
      'lead': 'Prowadzić grupę i decydować za wszystkich.',
      'culture': 'Historia, nauka, sztuka: to, co wszyscy cytują.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get perkFiveShort => 'Na twoim poziomie, a te z błędem wracają.';

  @override
  String get perkShelvesTitle => 'Książki w 15 minut i wszystkie kursy';

  @override
  String get perkShelvesLine =>
      'Wszystkie otwarte. Książek możesz też słuchać.';

  @override
  String get perkGapShort => 'Twoja pewność a to, jak często masz rację.';

  @override
  String get perkReadShort => 'Do otwarcia, kiedy zechcesz.';

  @override
  String get trialToday => 'Dziś · cały Astute+, za darmo';

  @override
  String trialReminder(int day) {
    return 'Dzień $day · przypominamy ci';
  }

  @override
  String trialCharge(int day, String price, String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'year': 'rocznie',
      'other': 'miesięcznie',
    });
    return 'Dzień $day · $price $_temp0, odnawiane automatycznie, dopóki nie anulujesz';
  }

  @override
  String chargedTodayRenews(String price, String suffix) {
    return '$price$suffix pobrane dziś, odnawiane automatycznie, dopóki nie anulujesz';
  }

  @override
  String renewsAfterFree(int days, String price, String suffix) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '$days dzień',
    );
    return '$_temp0 gratis, potem $price$suffix, odnawiane automatycznie, dopóki nie anulujesz';
  }

  @override
  String cancelHow(String where) {
    return 'Anuluj w dowolnej chwili: $where, najpóźniej 24 godziny przed odnowieniem.';
  }

  @override
  String get cancelWhereIos => 'Ustawienia › twoje imię › Subskrypcje';

  @override
  String get cancelWhereAndroid =>
      'Google Play › Płatności i subskrypcje › Subskrypcje';

  @override
  String storeAsking(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Pobieramy ceny z App Store…',
      'other': 'Pobieramy ceny z Google Play…',
    });
    return '$_temp0';
  }

  @override
  String storeUnreachable(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Nie udało się połączyć z App Store',
      'other': 'Nie udało się połączyć z Google Play',
    });
    return '$_temp0';
  }

  @override
  String get storeUnreachableLine =>
      'Ceny i darmowy okres próbny pochodzą ze sklepu. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get tryAgain => 'Spróbuj ponownie';

  @override
  String get purchasePending =>
      'Czekamy na zatwierdzenie. Astute+ otworzy się, gdy tylko płatność przejdzie.';

  @override
  String get oneMoment => 'Chwileczkę…';

  @override
  String get purchaseConfirming => 'Potwierdzamy płatność…';

  @override
  String get purchaseConfirmingSlow =>
      'Trwa to dłużej niż zwykle. Płatność jest bezpieczna: Astute+ włączy się samo.';

  @override
  String get closeLabel => 'Zamknij';

  @override
  String get thatDidNotGoThrough => 'To się nie powiodło.';

  @override
  String get plusIsBack => 'Astute+ wrócił.';

  @override
  String get nothingToRestore => 'Nie ma nic do przywrócenia na tym koncie.';

  @override
  String get planYearly => 'Rocznie';

  @override
  String get planMonthly => 'Miesięcznie';

  @override
  String get perYearShort => '/rok';

  @override
  String get perMonthShort => '/mies.';

  @override
  String get perYear => 'rocznie';

  @override
  String aMonth(String price) {
    return '$price miesięcznie';
  }

  @override
  String savePercent(int n) {
    return 'OSZCZĘDŹ $n%';
  }

  @override
  String get perMonth => 'miesięcznie';

  @override
  String get billedMonthly => 'rozliczane co miesiąc';

  @override
  String get cancelTheTrial => 'Anuluj okres próbny';

  @override
  String get cancelAnyTime => 'Anuluj, kiedy chcesz';

  @override
  String get restorePurchases => 'Przywróć zakupy';

  @override
  String get termsOfUse => 'Warunki';

  @override
  String get privacyPolicy => 'Prywatność';

  @override
  String planPrice(String label, String price, String per) {
    return '$label, $price $per';
  }

  @override
  String get pickASideNoRightAnswer =>
      'Wybierz stronę. Nie ma dobrej odpowiedzi.';

  @override
  String get estimateCloseEnough => 'Oszacuj. Blisko też się liczy.';

  @override
  String get tapToReveal => 'Dotknij, by odsłonić';

  @override
  String get verdictRight => 'Dobrze.';

  @override
  String get verdictClose => 'Wystarczająco blisko.';

  @override
  String get verdictWrong => 'Nie do końca.';

  @override
  String verdictSure(int pct) {
    return 'Byłeś pewien na $pct%.';
  }

  @override
  String verdictYouSaid(String given) {
    return 'Twoja odpowiedź: $given';
  }

  @override
  String verdictYouSaidSure(String given, int pct) {
    return 'Twoja odpowiedź: $given, pewność $pct%';
  }

  @override
  String verdictRightIs(String answer) {
    return 'Poprawna: $answer';
  }

  @override
  String verdictRightWithin(String answer, String low, String high) {
    return 'Poprawna: $answer (liczyło się od $low do $high)';
  }

  @override
  String get giveMeANudge => 'Daj mi podpowiedź';

  @override
  String get beingRightMattersLess =>
      'Mieć rację znaczy mniej niż wiedzieć, jak często ją masz.';

  @override
  String get writeItBeforeTheirs => 'Zapisz to, zanim przeczytasz ich wersję.';

  @override
  String get youAnsweredThisOne => 'Na tę już odpowiedziałeś.';

  @override
  String get reviewGotIt => 'Dobrze';

  @override
  String get reviewNotThisTime => 'Tym razem nie';

  @override
  String get reviewSkipped => 'Tę pominąłeś';

  @override
  String get reviewYourSide => 'Twoja strona';

  @override
  String get reviewYourAnswer => 'Twoja odpowiedź';

  @override
  String get reviewTapForWhy => 'Stuknij odpowiedź, by zobaczyć dlaczego.';

  @override
  String reviewYouSaid(String answer) {
    return 'Twoja odpowiedź: $answer';
  }

  @override
  String difficultyLabel(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'easy': 'Łatwa',
      'medium': 'Średnia',
      'hard': 'Trudna',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String commitBeforeYouTurn(String difficulty) {
    return '$difficulty · zadeklaruj się, zanim ją odwrócisz.';
  }

  @override
  String get yourAnswer => 'Odpowiedź';

  @override
  String get checkMyAnswer => 'Sprawdź moją odpowiedź';

  @override
  String get howSureAreYou => 'Jak bardzo jesteś pewien?';

  @override
  String percentSure(int n) {
    return '$n procent pewności';
  }

  @override
  String get inOneLineWhy => 'W jednym zdaniu — dlaczego?';

  @override
  String get because => 'Bo…';

  @override
  String get nowShowMeTheOtherSide => 'Teraz pokaż mi drugą stronę';

  @override
  String get skipShowMeAnyway => 'Pomiń — pokaż mimo to';

  @override
  String get youTookCaps => 'WYBRAŁEŚ';

  @override
  String get putSimplyCaps => 'NAJPROŚCIEJ';

  @override
  String get explainLikeImThree => 'Wytłumacz jak dziecku';

  @override
  String get whatTheOtherSideSaysCaps => 'CO MÓWI DRUGA STRONA';

  @override
  String get whatTheOtherSideSays => 'Co mówi druga strona';

  @override
  String theTrap(String trap) {
    return 'Pułapka: $trap';
  }

  @override
  String youTookTheSide(String side) {
    return 'Wybrałeś stronę: $side';
  }

  @override
  String atPercentSure(int n) {
    return ' z $n% pewności';
  }

  @override
  String youGotThisOne(String sure) {
    return 'Tę trafiłeś$sure';
  }

  @override
  String youSaidAnswer(String answer, String sure) {
    return 'Powiedziałeś $answer$sure';
  }

  @override
  String get swipeForTheNextOne => 'Przesuń po następną';

  @override
  String get musicSound => 'Dźwięk w kartach muzycznych';

  @override
  String get musicSoundIsOff => 'Dźwięk kart muzycznych jest wyłączony.';

  @override
  String get musicSoundTurnOn => 'Włącz';

  @override
  String get thatWasTheOnlyOne => 'To była jedyna';

  @override
  String get lastOne => 'Ostatnia';

  @override
  String deckEndTitle(String word) {
    return 'To już wszystkie: $word.';
  }

  @override
  String get deckEndAgain => 'Od początku';

  @override
  String indexOfN(int i, int n) {
    return '$i/$n';
  }

  @override
  String get couldNotRenderCard => 'Nie udało się narysować karty.';

  @override
  String get textCopiedInstead => 'Zamiast tego skopiowano tekst.';

  @override
  String get copiedToClipboard => 'Skopiowano do schowka.';

  @override
  String get rendering => 'Rysowanie…';

  @override
  String get theSourceGoesWithIt => 'Źródło idzie razem z nią';

  @override
  String get shareMyDay => 'Udostępnij';

  @override
  String climbedTo(String rung) {
    return 'Dziś wspiąłeś się na $rung';
  }

  @override
  String rightOfAsked(int right, int asked) {
    return '$right z $asked dobrze';
  }

  @override
  String saidSure(int sure) {
    return 'pewność $sure%';
  }

  @override
  String cardsCameBack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n karty sprzed kilku dni wracają: sprawdź, czy pamiętasz odpowiedzi',
      many: '$n kart sprzed kilku dni wraca: sprawdź, czy pamiętasz odpowiedzi',
      few:
          '$n karty sprzed kilku dni wracają: sprawdź, czy pamiętasz odpowiedzi',
      one: '1 karta sprzed kilku dni wraca: sprawdź, czy pamiętasz odpowiedź',
    );
    return '$_temp0';
  }

  @override
  String get cameBack => 'Pamiętasz jeszcze?';

  @override
  String get holdACardYouLike => 'Podoba się? Przytrzymaj';

  @override
  String likedToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n polubione dziś',
      many: '$n polubionych dziś',
      few: '$n polubione dziś',
      one: '1 polubiona dziś',
    );
    return '$_temp0';
  }

  @override
  String get liked => 'Polubione';

  @override
  String likedN(int n) {
    return 'Polubione · $n';
  }

  @override
  String get nothingLikedYet => 'Jeszcze nic polubionego';

  @override
  String get likeThisPill => 'Polub tę kartę';

  @override
  String get removeFromLiked => 'Usuń z polubionych';

  @override
  String get removedFromLiked => 'Usunięto z polubionych.';

  @override
  String get lessLikeThis => 'Mniej takich';

  @override
  String get whatYouLikedLandsHere => 'Te, które przeczytasz ponownie';

  @override
  String get holdToLikeLandsHere =>
      'Przytrzymaj kartę, która ci się podoba, a trafi tutaj — a aplikacja da ci więcej takich.';

  @override
  String get tapTheBookmarkLandsHere =>
      'Dotknij zakładki na karcie, a trafi tutaj — te, które zmieniły twoje myślenie, zachowane.';

  @override
  String get nudgeTitle => 'Twoja piątka jest gotowa';

  @override
  String get nudgeEveningTitle => 'Wciąż jest czas na twoją piątkę';

  @override
  String get nudgeBookTitle => 'Za darmo w tym tygodniu';

  @override
  String nudgeBookBody(String title, String author, int minutes) {
    return '$title, $author: najważniejsze idee w $minutes min.';
  }

  @override
  String get nudgeFreezeTitle => 'Twoje zamrożenie trzyma';

  @override
  String nudgeFreezeBody(String question) {
    return 'Wczoraj jest pokryte. Dziś: $question';
  }

  @override
  String get nudgeSureTitle => 'Tej byłeś pewien';

  @override
  String nudgeSureBody(String question, int sure) {
    return '$question — powiedziałeś $sure%.';
  }

  @override
  String nudgeTwoWeeksTitle(int read) {
    String _temp0 = intl.Intl.pluralLogic(
      read,
      locale: localeName,
      other: '$read karty',
      many: '$read kart',
      few: '$read karty',
      one: '$read kartę',
    );
    return 'Dwa tygodnie temu miałeś za sobą $_temp0';
  }

  @override
  String nudgeTwoWeeksBody(int gap, String question) {
    String _temp0 = intl.Intl.pluralLogic(
      gap,
      locale: localeName,
      other: '$gap punktu',
      many: '$gap punktów',
      few: '$gap punkty',
      one: '$gap punkt',
    );
    return 'Twoja pewność była o $_temp0 obok. Dziś: $question';
  }

  @override
  String nudgeTwoWeeksBodyNoGap(int answered, String question) {
    String _temp0 = intl.Intl.pluralLogic(
      answered,
      locale: localeName,
      other: '$answered odpowiedzi',
      many: '$answered odpowiedzi',
      few: '$answered odpowiedzi',
      one: '$answered odpowiedź',
    );
    return 'Dotąd $_temp0. Dziś: $question';
  }

  @override
  String get yourJourney => 'Twoja podróż';

  @override
  String journeySince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Od ostatniej wizyty, $days dnia temu',
      many: 'Od ostatniej wizyty, $days dni temu',
      few: 'Od ostatniej wizyty, $days dni temu',
      one: 'Od ostatniej wizyty, wczoraj',
      zero: 'Od ostatniej wizyty, dziś',
    );
    return '$_temp0';
  }

  @override
  String journeySinceMark(String n) {
    return '$n od ostatniej wizyty';
  }

  @override
  String get thePath => 'Ścieżka';

  @override
  String get youAreHere => 'JESTEŚ TUTAJ';

  @override
  String reachedOn(String date) {
    return 'Osiągnięto $date';
  }

  @override
  String readSoFar(int n, int of) {
    return 'Dotąd $n z $of przeczytanych';
  }

  @override
  String nRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n przeczytanej',
      many: '$n przeczytanych',
      few: '$n przeczytane',
      one: '$n przeczytana',
    );
    return '$_temp0';
  }

  @override
  String get topLevel => 'Najwyższy poziom';

  @override
  String plusNToday(int n) {
    return '+$n dziś';
  }

  @override
  String get bySubject => 'Według tematu';

  @override
  String get pts => 'punktów';

  @override
  String nStillWithYou(int n) {
    return '$n wciąż z tobą';
  }

  @override
  String nMoves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chwytu',
      many: '$n chwytów',
      few: '$n chwyty',
      one: '1 chwyt',
    );
    return '$_temp0';
  }

  @override
  String get scoreStartsToday =>
      'Twój wynik zaczyna się od dzisiejszej piątki.';

  @override
  String get anonymousUsage => 'Dane o użyciu';

  @override
  String get anonymousUsageLine =>
      'Jak używana jest aplikacja — co zostaje przeczytane, zachowane i powiedziane, i co nie działa — żeby następne karty były lepsze. Nigdy twoje imię, e-mail ani to, co piszesz.';

  @override
  String get usageOn => 'Udostępniane, bez twojego imienia i twoich słów.';

  @override
  String get usageOff => 'Nic już nie jest mierzone.';

  @override
  String get consentTitle => 'Pomożesz ulepszyć Astute?';

  @override
  String get consentLine =>
      'Udostępniaj, jak korzystasz z aplikacji — nigdy imienia, e-maila ani tego, co piszesz.';

  @override
  String get consentCardLine =>
      'Liczymy, jak używa się aplikacji, bez reklam i nigdy z twoim imieniem.';

  @override
  String get consentNo => 'Nie, dziękuję';

  @override
  String get consentYes => 'Tak, udostępniaj';

  @override
  String consentChangeLater(String profile, String setting) {
    return 'Możesz to zmienić w każdej chwili: $profile › $setting.';
  }

  @override
  String get genresTitle => 'Które części?';

  @override
  String get genresLine =>
      'Dotknij gatunku, żeby go pominąć. Przytrzymaj, a mniejsze tematy w środku otworzą się tuż pod nim.';

  @override
  String get partsOfferLine =>
      'Po kilku dniach znasz już karty. W każdym temacie zostaw części, które chcesz, a resztę pomiń.';

  @override
  String get partsOfferRow => 'Wybierz lubiane części każdego tematu';

  @override
  String get partsOfferChoose => 'Wybierz części';

  @override
  String get partsOfferNotNow => 'Nie teraz';

  @override
  String get insideGenre => 'W środku';

  @override
  String nOfSixOn(int n, int total) {
    return '$n z $total włączonych';
  }

  @override
  String get offInYourMix => 'poza twoim miksem';

  @override
  String continueGenresOn(int on, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total gatunku włączonego',
      many: '$total gatunków włączonych',
      few: '$total gatunków włączonych',
      one: '$total gatunku włączonego',
    );
    return 'Dalej · $on z $_temp0';
  }

  @override
  String get mixRarely => 'Rzadko';

  @override
  String get mixSometimes => 'Czasem';

  @override
  String get mixOften => 'Często';

  @override
  String get mixALot => 'Dużo';

  @override
  String get mixFull => 'Maksymalnie';

  @override
  String get forYouChip => 'DLA CIEBIE';

  @override
  String get againChip => 'ZNOWU';

  @override
  String get magicLine =>
      'Pięć kart dziennie wybranych dla ciebie: z twojego miksu, na twoim poziomie, a te, w których się mylisz, wracają. Od jutra.';

  @override
  String get plusCardHeadline => 'Wszystkie pięć, twoje.';

  @override
  String get plusCardLine =>
      'Pięć kart dziennie z twojego miksu, na twoim poziomie. Twoja podróż. Całe twoje archiwum.';

  @override
  String get archiveBeforeThisWeek => 'Sprzed tego tygodnia';

  @override
  String get weekKeptThreeOwn =>
      'Siedem dni z rzędu: jutro trzy z pięciu są twoje.';

  @override
  String get weekKeptSundayFourOwn =>
      'Siedem dni z rzędu, a jutro niedziela: cztery z pięciu są twoje.';

  @override
  String get topOfTheWeek => 'Top tygodnia';

  @override
  String get topOfTheMonth => 'Top miesiąca';

  @override
  String topIn(String subject) {
    return 'Top: $subject';
  }

  @override
  String get topLineWeek =>
      'Najczęściej lubiane, zachowane i opowiadane w ostatnich 7 dniach';

  @override
  String get topLineMonth =>
      'Najczęściej lubiane, zachowane i opowiadane w ostatnich 30 dniach';

  @override
  String get topWeek => 'Tydzień';

  @override
  String get topMonth => 'Miesiąc';

  @override
  String topReaders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n czytelnika',
      many: '$n czytelników',
      few: '$n czytelnicy',
      one: '1 czytelnik',
    );
    return '$_temp0';
  }

  @override
  String get topPicksTitle => 'Wybór Astute';

  @override
  String get topPicksLine => 'Dobre karty na początek.';

  @override
  String get readMark => 'Przeczytana';

  @override
  String get lovedSinceTheStart => 'Najbardziej lubiane od początku';

  @override
  String lovedIn(String subject) {
    return 'Najbardziej lubiane: $subject';
  }

  @override
  String get lovedLine =>
      'To, co czytelnicy zachowywali najczęściej, a ty jeszcze nie czytałeś';

  @override
  String get forYouShelf => 'Dla ciebie';

  @override
  String get forYouLine => 'To, co twoje czytanie stawia na pierwszym miejscu';

  @override
  String get cardComing => 'Wczytywanie';

  @override
  String get cardNoSignal => 'Brak połączenia';

  @override
  String get cardNoSignalLine => 'Pojawi się, gdy znów będziesz online.';

  @override
  String get exploreOffline =>
      'Jesteś offline. To Odkrywaj w wersji z ostatniego odczytu.';

  @override
  String get askYourselfCaps => 'ZAPYTAJ SIEBIE';

  @override
  String get themeMyths => 'Obalone mity';

  @override
  String get themeMythsLine => 'W co wierzy prawie każdy i dlaczego to błąd';

  @override
  String get themeParadoxes => 'Paradoksy';

  @override
  String get themeParadoxesLine =>
      'Dwie prawdy, które nie powinny być prawdziwe naraz';

  @override
  String get themeNumbers => 'Liczby, które zaskakują';

  @override
  String get themeNumbersLine => 'Gdzie zwrotem akcji jest liczba';

  @override
  String get themePractical => 'Na dziś';

  @override
  String get themePracticalLine =>
      'Coś do wypróbowania albo do wtrącenia w rozmowie, jeszcze przed wieczorem';

  @override
  String get themeOrigins => 'Skąd się wzięło';

  @override
  String get themeOriginsLine => 'Początki rzeczy, których używasz codziennie';

  @override
  String get themeStories => 'Prawdziwe historie';

  @override
  String get themeStoriesLine => 'Rzeczy, które naprawdę się wydarzyły';

  @override
  String get storyHint =>
      'Stuknij, by przejść dalej · przytrzymaj, by wstrzymać';

  @override
  String get storyTapOn => 'Stuknij, by przejść dalej';

  @override
  String get storyPrevious => 'Wstecz';

  @override
  String get storyClose => 'Zamknij historię';

  @override
  String get storySave => 'Zachowaj';

  @override
  String get storySaved => 'Zachowana';

  @override
  String get storyShare => 'Udostępnij';

  @override
  String get storyOpenCard => 'Otwórz kartę';

  @override
  String get themeDebates => 'Wybierz stronę';

  @override
  String get themeDebatesLine =>
      'Nie ma dobrej odpowiedzi, jest tylko lepszy argument';

  @override
  String get themeWorkItOut => 'Policz to';

  @override
  String get themeWorkItOutLine => 'Zgadnij liczbę, zanim zdradzi ją karta';

  @override
  String get themeSeen => 'Do obejrzenia';

  @override
  String get themeSeenLine => 'Karty, które rysują swój sens';

  @override
  String get themeSharpest => 'Dla najbystrzejszych';

  @override
  String get themeSharpestLine => 'Najtrudniejsze karty, jakie są';

  @override
  String get themePast0 => 'Świat starożytny';

  @override
  String get themePast1 => 'Od XVII do XIX wieku';

  @override
  String get themePast2 => 'Ubiegłe stulecie';

  @override
  String get themePastLine => 'Za każdym razem inna epoka';

  @override
  String get themePlace0 => 'Azja i Bliski Wschód';

  @override
  String get themePlace1 => 'Ameryki';

  @override
  String get themePlace2 => 'Europa';

  @override
  String get themePlaceLine => 'Za każdym razem inna część świata';

  @override
  String get themeTrueOrFalse => 'Prawda czy fałsz?';

  @override
  String get themeTrueOrFalseLine =>
      'Zdecyduj, zanim odwrócisz. Większość się myli';

  @override
  String get themeReasoning => 'Samo rozumowanie';

  @override
  String get themeReasoningLine =>
      'Nic do zapamiętania: tylko sposób, by to przemyśleć';

  @override
  String get themeIdeas => 'Wielkie idee';

  @override
  String get themeIdeasLine => 'Teoria stojąca za rzeczami, jedna idea naraz';

  @override
  String get themeCurious => 'Z czystej ciekawości';

  @override
  String get themeCuriousLine => 'Dla przyjemności poznania dlaczego';

  @override
  String get themeMoving => 'W ruchu';

  @override
  String get themeMovingLine => 'Co zmienia się teraz i dlaczego to ważne';

  @override
  String get themeHowItWorks => 'Jak to naprawdę działa';

  @override
  String get themeHowItWorksLine => 'Mechanizm za czymś, co widzisz codziennie';

  @override
  String get themePuzzles => 'Łamigłówki';

  @override
  String get themePuzzlesLine => 'Zagadki na długopis i minutę';

  @override
  String weekRecapMore(int n) {
    return 'Jeszcze $n z twojego tygodnia z Astute+';
  }

  @override
  String get weekReviewTitle => 'Powtórz tydzień';

  @override
  String get weekReviewLine =>
      'Pytania z twoich kart z tego tygodnia. Odpowiedz na nie jeszcze raz: tak zostają w głowie.';

  @override
  String get weekReviewGo => 'Powtórz';

  @override
  String get weekReviewNone =>
      'Karty przeczytane w tym tygodniu wracają tutaj do powtórki.';

  @override
  String get plusInTheApp =>
      'Astute+ jest w aplikacji: pobierz Astute na iPhone\'a lub Androida, aby zacząć darmowy okres próbny.';

  @override
  String get purchaseComplete => 'Zakup zakończony.';

  @override
  String get trialStartedTitle => 'Darmowy okres próbny rozpoczęty.';

  @override
  String get successWelcome =>
      'Witaj w Astute+. Dzisiejsze pięć kart jest gotowe.';

  @override
  String successWelcomeNamed(String name) {
    return 'Witaj w Astute+, $name. Dzisiejsze pięć kart jest gotowe.';
  }

  @override
  String get successWelcomeTomorrow =>
      'Witaj w Astute+. Jutrzejsza piątka jest cała twoja.';

  @override
  String successWelcomeTomorrowNamed(String name) {
    return 'Witaj w Astute+, $name. Jutrzejsza piątka jest cała twoja.';
  }

  @override
  String get successFiveCards => '5 kart dziennie';

  @override
  String get successArchive => 'Całe archiwum';

  @override
  String successPlanName(String plan) {
    return 'Astute+ $plan';
  }

  @override
  String successFreeUntil(String date, String price, String suffix) {
    return 'Za darmo do $date, potem $price$suffix';
  }

  @override
  String successRenewsLine(String date, String price, String suffix) {
    return 'Odnawia się $date · $price$suffix';
  }

  @override
  String get successReceipt => 'Paragon';

  @override
  String get letsStart => 'Zaczynajmy';

  @override
  String successFootFirstCharge(String date) {
    return 'Pierwsza płatność $date · anuluj w każdej chwili';
  }

  @override
  String successFootRenews(String date) {
    return 'Odnawia się $date · anuluj w każdej chwili';
  }

  @override
  String get tryToday => 'WYPRÓBUJ DZIŚ';

  @override
  String minutesShort(int n) {
    return '$n MIN';
  }

  @override
  String get sideOr => 'czy';

  @override
  String get nextStep => 'Następny krok';

  @override
  String get showAllSteps => 'Pokaż wszystko';

  @override
  String get revealSeePicture => 'Zobacz rysunek';

  @override
  String get revealPlayScene => 'Wypróbuj sam';

  @override
  String get revealBackToAnswer => 'Wróć do odpowiedzi';

  @override
  String get revealShowWorking => 'Pokaż tok rozumowania';

  @override
  String get sceneLockIn => 'Zatwierdź';

  @override
  String get placeItDrag => 'Przeciągnij wzdłuż linijki.';

  @override
  String get placeItHappy => 'Tak zostawiasz?';

  @override
  String get placeItEstimate => 'Twój szacunek';

  @override
  String get placeItNotSet => 'jeszcze nie ustawiono';

  @override
  String get placeItLock => 'Zatwierdź mój szacunek';

  @override
  String get sceneYou => 'TY';

  @override
  String get sceneTruth => 'PRAWDA';

  @override
  String get sceneTryAgain => 'Jeszcze raz';

  @override
  String get sceneDrawHint => 'Narysuj palcem, jak myślisz';

  @override
  String get sceneHoldHint => 'Przytrzymaj';

  @override
  String get sceneSwipeHint => 'Przesuń lub dotknij';

  @override
  String get sceneCluesHint => 'Wybierz teraz albo odkryj kolejną wskazówkę';

  @override
  String get sceneNextClue => 'Kolejna wskazówka';

  @override
  String get sceneTranslateHint => 'Dotknij zaznaczonego zwrotu';

  @override
  String get sceneTrickHint => 'Dotknij części, która myli';

  @override
  String get sceneWhyHint => 'Dotykaj dalej, aż do korzenia';

  @override
  String get sceneTapToPick => 'Dotknij swój wybór';

  @override
  String get sceneShowMe => 'Pokaż';

  @override
  String get sceneYourGuess => 'Twój typ';

  @override
  String sceneNOfM(int n, int m) {
    return '$n z $m';
  }

  @override
  String get reportProblem => 'Zgłoś problem';

  @override
  String get reportedThanks => 'Zgłoszono. Dziękujemy.';

  @override
  String get reportTitle => 'Co jest nie tak z tą kartą?';

  @override
  String get reportLead =>
      'Każde zgłoszenie sprawdzamy w źródłach i poprawiamy kartę.';

  @override
  String get reportFact => 'Fakt jest błędny';

  @override
  String get reportAnswer => 'Odpowiedź oznaczona jako poprawna jest błędna';

  @override
  String get reportSource => 'Źródło tego nie potwierdza';

  @override
  String get reportUnclear => 'Jest niejasne';

  @override
  String get reportTypo => 'Literówka lub rozjechana linijka';

  @override
  String get reportOther => 'Coś innego';

  @override
  String get reportNoteHint => 'Coś, co pomoże nam to sprawdzić (opcjonalnie)';

  @override
  String get reportSend => 'Wyślij';

  @override
  String get reportSentToast => 'Dziękujemy. Sprawdzimy to.';

  @override
  String get journeyPointsOff => 'punktów obok';

  @override
  String journeyOffNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jeszcze $n odpowiedzi z pewnością i zmierzymy.',
      many: 'Jeszcze $n odpowiedzi z pewnością i zmierzymy.',
      few: 'Jeszcze $n odpowiedzi z pewnością i zmierzymy.',
      one: 'Jeszcze jedna odpowiedź z pewnością i zmierzymy.',
    );
    return '$_temp0';
  }

  @override
  String get journeyYourScore => 'Twój wynik';

  @override
  String journeyPointsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'punktu',
      many: 'punktów',
      few: 'punkty',
      one: 'punkt',
    );
    return '$_temp0';
  }

  @override
  String journeyGainedIn(String n) {
    return '+$n w 4 tygodnie';
  }

  @override
  String journeyWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'W tym tygodniu masz na razie $n punktu.',
      many: 'W tym tygodniu masz na razie $n punktów.',
      few: 'W tym tygodniu masz na razie $n punkty.',
      one: 'W tym tygodniu masz na razie 1 punkt.',
    );
    return '$_temp0';
  }

  @override
  String journeyWeekOf(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tydzień od $date przyniósł ci $n punktu.',
      many: 'Tydzień od $date przyniósł ci $n punktów.',
      few: 'Tydzień od $date przyniósł ci $n punkty.',
      one: 'Tydzień od $date przyniósł ci 1 punkt.',
    );
    return '$_temp0';
  }

  @override
  String journeyCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kart',
      many: '$n kart',
      few: '$n karty',
      one: '1 karta',
    );
    return '$_temp0';
  }

  @override
  String journeyScoreCaption(String date) {
    return 'Twój wynik na koniec każdego tygodnia od $date. Dotknij punktu, aby zobaczyć ten tydzień.';
  }

  @override
  String journeyLevelOf(int n, int of) {
    return 'Poziom $n z $of';
  }

  @override
  String journeyStepFrom(String what, String rung) {
    return '$what\ndo poziomu „$rung”';
  }

  @override
  String journeyToGoCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kart',
      many: '$n kart',
      few: '$n karty',
      one: '1 karta',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n odpowiedzi',
      many: '$n odpowiedzi',
      few: '$n odpowiedzi',
      one: '1 odpowiedź',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n odpowiedzi z pewnością',
      many: '$n odpowiedzi z pewnością',
      few: '$n odpowiedzi z pewnością',
      one: '1 odpowiedź z pewnością',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n utrzymanej karty',
      many: '$n utrzymanych kart',
      few: '$n utrzymane karty',
      one: '1 utrzymana karta',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punktu',
      many: '$n punktów',
      few: '$n punkty',
      one: '1 punkt',
    );
    return '$_temp0';
  }

  @override
  String get journeyWorth => 'Równowartość';

  @override
  String journeyBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n książki',
      many: '$n książek',
      few: '$n książki',
      one: '1 książka',
    );
    return '$_temp0';
  }

  @override
  String journeyOrDocumentaries(int h) {
    return 'albo $h godz dokumentów';
  }

  @override
  String journeyToFirstBook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jeszcze $n do pierwszej książki',
      many: 'jeszcze $n do pierwszej książki',
      few: 'jeszcze $n do pierwszej książki',
      one: 'jeszcze 1 do pierwszej książki',
    );
    return '$_temp0';
  }

  @override
  String get journeyInARow => 'Z rzędu';

  @override
  String journeyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dni',
      many: '$n dni',
      few: '$n dni',
      one: '1 dzień',
    );
    return '$_temp0';
  }

  @override
  String journeyBestActive(int best, int active, int days) {
    return 'Rekord $best · $active z $days';
  }

  @override
  String journeySubjectsOf(int n, int of) {
    return '$n z $of';
  }

  @override
  String journeySubjectsDashed(String month) {
    return 'tematów · przerywana: $month';
  }

  @override
  String get journeySubjects => 'tematów';

  @override
  String get journeyHowHard => 'Jak trudne';

  @override
  String get journeyOfThree => 'na 3';

  @override
  String get journeyHardNow => 'Karty, które otwierasz.';

  @override
  String journeyHardThen(String v, String month) {
    return 'Karty, które otwierasz. $v za $month';
  }

  @override
  String get journeyReadingTime => 'Czas czytania';

  @override
  String journeyHoursMinutes(int h, String m) {
    return '$h godz $m';
  }

  @override
  String journeyMinutes(int m) {
    return '$m min';
  }

  @override
  String journeyMinAWeek(int now, int was) {
    return '$now min tygodniowo, na początku $was min';
  }

  @override
  String journeyMinThisWeek(int m) {
    return '$m min w tym tygodniu';
  }

  @override
  String journeyPointsOffFrom(int was) {
    return 'punktów obok, wcześniej $was';
  }

  @override
  String journeyRungOrLess(String rung, int n) {
    return '$rung · maks. $n';
  }

  @override
  String get journeyRightWhenSure => 'Trafne przy pewności';

  @override
  String journeyFromIn(String v, String month) {
    return 'Za $month: $v';
  }

  @override
  String get journeyMovesTitle => 'Wyłapane chwyty';

  @override
  String get journeySureEmpty => 'Pojawi się, gdy odpowiesz na 80% lub więcej.';

  @override
  String get journeyMovesEmpty =>
      'Pojawi się, gdy wyłapiesz chwyt na dwóch kartach.';

  @override
  String get journeyMissedEmpty =>
      'Sześć odpowiedzi w drugim temacie i jest zmierzony.';

  @override
  String get journeyFillsAsYouRead => 'Wypełnia się, gdy czytasz.';

  @override
  String journeyOfN(int n) {
    return 'z $n';
  }

  @override
  String journeyNewest(String name) {
    return 'Najnowszy: $name';
  }

  @override
  String journeyStillWithYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'karty wciąż z tobą',
      many: 'kart wciąż z tobą',
      few: 'karty wciąż z tobą',
      one: 'karta wciąż z tobą',
    );
    return '$_temp0';
  }

  @override
  String journeyRecallDays(int right, int of, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dniach',
      many: '$days dniach',
      few: '$days dniach',
      one: 'dniu',
    );
    return '$right z $of po $_temp0';
  }

  @override
  String journeyRecallWeeks(int right, int of, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks tygodniach',
      many: '$weeks tygodniach',
      few: '$weeks tygodniach',
      one: 'tygodniu',
    );
    return '$right z $of po $_temp0';
  }

  @override
  String journeyActiveDays(int active, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dnia',
      many: '$days dni',
      few: '$days dni',
      one: '1 dnia',
    );
    return '$active z $_temp0';
  }

  @override
  String get journeyMostlyMorning => 'Głównie rano';

  @override
  String get journeyMostlyAfternoon => 'Głównie po południu';

  @override
  String get journeyMostlyEvening => 'Głównie wieczorem';

  @override
  String get journeyMostlyNight => 'Głównie w nocy';

  @override
  String get journeyInTime => 'W czasie';

  @override
  String journeyYears(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nString roku',
      many: '$nString lat',
      few: '$nString lata',
      one: '$nString rok',
    );
    return '$_temp0';
  }

  @override
  String journeyFromEra(String era) {
    return 'od $era do dziś';
  }

  @override
  String get journeyEraAncient => 'starożytności';

  @override
  String get journeyEraMedieval => 'średniowiecza';

  @override
  String get journeyEraEarlyModern => 'XVI wieku';

  @override
  String get journeyEraNineteenth => 'XIX wieku';

  @override
  String get journeyEraTwentieth => 'XX wieku';

  @override
  String get journeyEraRecent => '2000';

  @override
  String get journeyInPlace => 'Na świecie';

  @override
  String journeyRegions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n regionu',
      many: '$n regionów',
      few: '$n regiony',
      one: '1 region',
    );
    return '$_temp0';
  }

  @override
  String journeyPlacesAndSpace(String list) {
    return '$list i kosmos';
  }

  @override
  String get journeyRegionAmericas => 'Ameryki';

  @override
  String get journeyRegionEurope => 'Europa';

  @override
  String get journeyRegionAsia => 'Azja';

  @override
  String get journeyRegionOceania => 'Oceania';

  @override
  String get journeyRegionAfrica => 'Afryka';

  @override
  String get journeyRegionMiddleEast => 'Bliski Wschód';

  @override
  String get journeyTopics => 'Wątki';

  @override
  String journeyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n poznanego',
      many: '$n poznanych',
      few: '$n poznane',
      one: '1 poznany',
    );
    return '$_temp0';
  }

  @override
  String journeyTopicsMost(int n, String subject) {
    return '$n z nich: $subject';
  }

  @override
  String get journeyWords => 'Słowa';

  @override
  String journeyNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nowego',
      many: '$n nowych',
      few: '$n nowe',
      one: '1 nowe',
    );
    return '$_temp0';
  }

  @override
  String get anotherOne => 'Inna';

  @override
  String answerIs(String said) {
    return 'Odpowiedź: $said';
  }

  @override
  String get answeredAlready => 'Już odpowiedziana';

  @override
  String get anyCard => 'Dowolny temat, dowolna półka, jedna karta';

  @override
  String betN(int n) {
    return 'Postaw $n';
  }

  @override
  String get betWord => 'Postaw';

  @override
  String get biggerLabel => 'Większe';

  @override
  String get biggerYouGotIt => 'Większe · trafione';

  @override
  String cameBackAfterDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Po $n dniach',
      many: 'Po $n dniach',
      few: 'Po $n dniach',
      one: 'Po jednym dniu',
    );
    return '$_temp0';
  }

  @override
  String get cameBackAfterWeek => 'Po tygodniu';

  @override
  String cameBackAfterWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Po $n tygodniach',
      many: 'Po $n tygodniach',
      few: 'Po $n tygodniach',
      one: 'Po tygodniu',
    );
    return '$_temp0';
  }

  @override
  String get check => 'Sprawdź';

  @override
  String closerDone(String said, int right, int steps) {
    return 'To $said. Trafione: $right z $steps.';
  }

  @override
  String closerNoLess(String v) {
    return 'Nie: to mniej niż $v.';
  }

  @override
  String closerNoMore(String v) {
    return 'Nie: to więcej niż $v.';
  }

  @override
  String get closerStart => 'Trzy kroki, żeby się zbliżyć.';

  @override
  String closerYesLess(String v) {
    return 'Tak: to mniej niż $v.';
  }

  @override
  String closerYesMore(String v) {
    return 'Tak: to więcej niż $v.';
  }

  @override
  String get didYouKnow => 'Czy to wiesz?';

  @override
  String get didYouKnowLine =>
      'Odwróć, a potem: nowe dla ciebie czy już to znasz?';

  @override
  String get dragToSet => 'Przeciągnij, aby ustawić';

  @override
  String get dykAgain => 'Jeszcze raz';

  @override
  String dykKnew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Znanych: $n',
      many: 'Znanych: $n',
      few: 'Znane: $n',
      one: 'Znana: 1',
      zero: 'Znane: żadna',
    );
    return '$_temp0';
  }

  @override
  String dykNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nowych dla ciebie',
      many: '$n nowych dla ciebie',
      few: '$n nowe dla ciebie',
      one: '1 nowa dla ciebie',
      zero: 'Dziś nic nowego',
    );
    return '$_temp0';
  }

  @override
  String get eraShortAncient => 'Starożytność';

  @override
  String get eraShortEarlyModern => '1500–1800';

  @override
  String get eraShortMedieval => 'Średniowiecze';

  @override
  String get eraShortNineteenth => 'XIX wiek';

  @override
  String get eraShortRecent => 'XXI wiek';

  @override
  String get eraShortTwentieth => 'XX wiek';

  @override
  String get fewCards => 'W kilku kartach';

  @override
  String get fewCardsLine => 'Gdy jedna karta nie wystarczy, by to wyjaśnić';

  @override
  String get firstLabel => 'Od';

  @override
  String get forYouNow => 'Dla ciebie, teraz';

  @override
  String get hardBadge => 'Trudne';

  @override
  String hidesIn(String where) {
    return 'Temat: $where';
  }

  @override
  String get howSure => 'Na ile mam pewność i dlaczego?';

  @override
  String inRange(int pts, String said) {
    return 'Trafione: +$pts pkt. To $said.';
  }

  @override
  String inYourMoves(int n) {
    return 'W twoich ruchach · $n×';
  }

  @override
  String itIs(String said) {
    return 'To $said.';
  }

  @override
  String get knewIt => 'Znam to';

  @override
  String get less => 'Mniej';

  @override
  String get lookFirst => 'Spójrz na wykres, zanim uwierzysz w nagłówek.';

  @override
  String minutesLabel(int n) {
    return '$n min';
  }

  @override
  String missedRange(String said) {
    return 'Pudło: to $said.';
  }

  @override
  String get modeBigger => 'Co jest większe?';

  @override
  String get modeCloser => 'Coraz bliżej';

  @override
  String get modePick => 'Wybierz jedną';

  @override
  String get modeRange => 'Obstaw przedział';

  @override
  String get modeSlide => 'Przesuń';

  @override
  String get modeStake => 'Postaw zakład';

  @override
  String get monthShelfLine => 'Co miesiąc nowy temat, ten sam dla wszystkich';

  @override
  String moodMeta(int cards, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards karty',
      many: '$cards kart',
      few: '$cards karty',
      one: '1 karta',
    );
    return '$_temp0 · $minutes min';
  }

  @override
  String get moodTime => 'Ile masz czasu';

  @override
  String get moodTitle => 'Twój nastrój, twoje minuty';

  @override
  String get moodTone => 'Ton';

  @override
  String get more => 'Więcej';

  @override
  String moreOrLess(String v) {
    return 'Więcej czy mniej niż $v?';
  }

  @override
  String get moveComparedToWhat => 'Dużo czy mało?';

  @override
  String get moveComparedToWhatLine =>
      '„Wzrost o 30%” nic nie znaczy, dopóki nie wiesz: w porównaniu z czym?';

  @override
  String get askingTitle => 'Po pytaniu z każdego tematu';

  @override
  String askingIn(String subject) {
    return 'Pytania: $subject';
  }

  @override
  String get askingLine =>
      'Te same dla wszystkich. Najpierw odpowiedz, potem zobacz dlaczego';

  @override
  String get moveSampling => 'Kogo brakuje w danych?';

  @override
  String get moveSamplingLine =>
      'Każda statystyka jednych liczy, a innych pomija. To, kogo zabrakło, może odwrócić odpowiedź';

  @override
  String nOfM(int at, int of) {
    return '$at z $of';
  }

  @override
  String get newMove => 'Nowość dla ciebie';

  @override
  String get newToMe => 'Nowe dla mnie';

  @override
  String get notEnoughPoints => 'Za mało punktów';

  @override
  String get notSureLine => 'Jedna karta z dowolnego miejsca w Astute';

  @override
  String get notSureTitle => 'Nie wiesz, od czego zacząć?';

  @override
  String get openWord => 'Otwórz';

  @override
  String get pickOneFirst => 'Najpierw wybierz';

  @override
  String rangeWidth(int w, int pts) {
    return '±$w · $pts pkt';
  }

  @override
  String get rightLastTime => 'Ostatnio dobrze';

  @override
  String get sayFalse => 'Fałsz';

  @override
  String get sayTrue => 'Prawda';

  @override
  String get seriesAnchors => 'Pierwsze wrażenia';

  @override
  String get seriesGrowth => 'Liczby, które uciekają';

  @override
  String seriesMeta(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n karty',
      many: '$n kart',
      few: '$n karty',
      one: '$n karta',
    );
    return '$_temp0 · około $m min';
  }

  @override
  String get seriesOdds => 'Kłamliwe prawdopodobieństwa';

  @override
  String get seriesRetold => 'Historia opowiedziana na nowo';

  @override
  String seriesStrand(String name) {
    return '$name w kilku kartach';
  }

  @override
  String get seriesStudies => 'Dlaczego badania wprowadzają w błąd';

  @override
  String showAllN(int n) {
    return 'Pokaż wszystkie ($n)';
  }

  @override
  String get showFewer => 'Pokaż mniej';

  @override
  String get sixtyAgain => 'Zagraj jeszcze raz';

  @override
  String sixtyIn(int s) {
    return 'w $s s';
  }

  @override
  String get sixtyLine => 'Osiem razy prawda czy fałsz. Zaufaj intuicji';

  @override
  String get sixtyPerfect => 'Wszystkie osiem dobrze.';

  @override
  String sixtyScore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Na razie $n dobrze',
      many: 'Na razie $n dobrze',
      few: 'Na razie $n dobrze',
      one: 'Na razie 1 dobrze',
      zero: 'Na razie żadnej dobrze',
    );
    return '$_temp0';
  }

  @override
  String get sixtySecondsFor => 'sekund na osiem\nrazy prawda czy fałsz';

  @override
  String sixtySecondsLeft(int s) {
    return '$s s';
  }

  @override
  String get sixtyStart => 'Start';

  @override
  String get sixtyTimeUp => 'zanim skończył się czas';

  @override
  String get sixtyTitle => 'Sześćdziesiąt sekund';

  @override
  String slideOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punktu różnicy.',
      many: '$n punktów różnicy.',
      few: '$n punkty różnicy.',
      one: '1 punkt różnicy.',
      zero: 'Idealnie.',
    );
    return '$_temp0';
  }

  @override
  String get stakeLabel => 'Stawka';

  @override
  String stepOf(int at, int of) {
    return 'Krok $at z $of';
  }

  @override
  String get surpriseMe => 'Zaskocz mnie';

  @override
  String get tapIfBigger => 'Stuknij, jeśli większe';

  @override
  String get tapToTurn => 'Stuknij, by odwrócić';

  @override
  String get tfRight => 'Dobrze. Otwórz, żeby poznać powód.';

  @override
  String tfWrong(String side) {
    return 'To $side. Otwórz, żeby poznać powód.';
  }

  @override
  String theAnswer(String said) {
    return 'Odpowiedź: $said.';
  }

  @override
  String leanHint(String or) {
    return 'Przesuń „$or” tam, gdzie stoisz';
  }

  @override
  String leanHow(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '1': 'trochę',
      '2': 'raczej',
      '3': 'zdecydowanie',
      'other': 'w pełni',
    });
    return '$_temp0';
  }

  @override
  String leanSays(String side, String how) {
    return '$side, $how';
  }

  @override
  String leanTook(String side) {
    return 'Twój wybór: $side';
  }

  @override
  String leanVerdict(String says) {
    return '$says. Otwórz, żeby poznać drugą stronę.';
  }

  @override
  String get spotTitle => 'Znajdź fałsz';

  @override
  String get spotLine =>
      'Cztery twierdzenia. Trzy są prawdziwe, jedno jest fałszywe.';

  @override
  String get spotPrompt => 'Stuknij to, które uważasz za fałszywe';

  @override
  String get spotConfirm => 'To jest fałszywe';

  @override
  String get spotFound => 'Znalezione. Pozostałe trzy są prawdziwe.';

  @override
  String get spotMissed =>
      'Nie to: jest prawdziwe. Fałszywe jest przekreślone.';

  @override
  String get spotWhy => 'Stuknij dowolne, żeby przeczytać dlaczego';

  @override
  String get spotYours => 'Twój wybór';

  @override
  String get todayLabel => 'Dziś';

  @override
  String get toneCurious => 'Ciekawe';

  @override
  String get toneLight => 'Lekkie';

  @override
  String get toneSerious => 'Poważne';

  @override
  String get toneTough => 'Trudne';

  @override
  String get unmaskBack => 'Pokaż jak w oryginale';

  @override
  String get unmaskFlipped => 'Odwróć właściwie';

  @override
  String get unmaskLine => 'Te same liczby, inny obraz';

  @override
  String get unmaskStretched => 'Użyj uczciwej skali';

  @override
  String get unmaskTitle => 'Zdemaskuj wykres';

  @override
  String get unmaskTotals => 'Porównaj uczciwie';

  @override
  String get unmaskTruncated => 'Zacznij oś od zera';

  @override
  String get unmaskWindow => 'Pokaż całą serię';

  @override
  String get unmaskMisleadTitle => 'Wykresy, które wprowadzają w błąd';

  @override
  String get unmaskMisleadLine =>
      'Liczby są prawdziwe. Sztuczka tkwi w rysunku.';

  @override
  String get unmaskAsk => 'Ten wykres wprowadza w błąd. Widzisz, jak?';

  @override
  String get unmaskShowTrick => 'Pokaż sztuczkę';

  @override
  String get unmaskHideTrick => 'Ukryj sztuczkę';

  @override
  String get unmaskOriginal => 'Oryginał';

  @override
  String get unmaskCorrected => 'Poprawiony';

  @override
  String unmaskTrickTruncated(String from) {
    return 'Oś zaczyna się od $from, a nie od zera.';
  }

  @override
  String unmaskTrickZoomed(String low, String high) {
    return 'Oś obejmuje tylko zakres od $low do $high, więc mała zmiana wygląda na ogromną.';
  }

  @override
  String unmaskTrickWide(String low, String high) {
    return 'Oś biegnie od $low do $high, więc prawdziwa zmiana wygląda płasko.';
  }

  @override
  String unmaskTrickWindow(String shown, String all) {
    return 'Pokazuje tylko $shown, choć dane obejmują $all.';
  }

  @override
  String get unmaskTrickTotals =>
      'Porównuje surowe sumy zamiast uczciwej miary.';

  @override
  String get unmaskTrickFlippedRise =>
      'Oś jest odwrócona, więc wzrost wygląda jak spadek.';

  @override
  String get unmaskTrickFlippedFall =>
      'Oś jest odwrócona, więc spadek wygląda jak wzrost.';

  @override
  String get whatIfTrue => 'A jeśli to prawda?';

  @override
  String get whatIfTrueLine => 'Karty, które działają dalej po zamknięciu';

  @override
  String get whatYouBelieve => 'W co wierzysz';

  @override
  String get wrongLastTime => 'Ostatnio źle';

  @override
  String youLose(int n) {
    return 'Tracisz $n.';
  }

  @override
  String youWin(int n) {
    return 'Wygrywasz $n.';
  }

  @override
  String get yourPick => 'Twój wybór';

  @override
  String placeNearYou(String place) {
    return 'Blisko ciebie · $place';
  }

  @override
  String placeYourRegion(String place) {
    return 'Twój region · $place';
  }

  @override
  String placeYourCountry(String place) {
    return 'Twój kraj · $place';
  }

  @override
  String get sundayOneMore => 'Niedziela: jedna więcej, wybrana dla ciebie';

  @override
  String get whereYouLive => 'Tam, gdzie mieszkasz';

  @override
  String get whereYouLiveLine =>
      'Najpierw twoje miasto, potem region, potem kraj';

  @override
  String get whereYouLiveAsk =>
      'Karty o twoim mieście, regionie i kraju: najwyżej jedna dziennie, i ta półka. Zapisujemy tylko miasto, nigdy to, gdzie dokładnie jesteś.';

  @override
  String get whereYouLiveSwitchOn => 'Włącz';

  @override
  String get gateUpdateTitle => 'Zaktualizuj Astute';

  @override
  String gateUpdateLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Nowa czeka w App Store',
      'google': 'Nowa czeka w Google Play',
      'other': 'Nowa czeka w twoim sklepie z aplikacjami',
    });
    return 'Z tej wersji nie da się już dalej korzystać. $_temp0 — z twoimi kartami i serią, tak jak były.';
  }

  @override
  String get gateUpdateButton => 'Aktualizuj';

  @override
  String get gateSoftTitle => 'Nowa wersja Astute jest gotowa';

  @override
  String gateSoftLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Czeka w App Store.',
      'google': 'Czeka w Google Play.',
      'other': 'Czeka w twoim sklepie z aplikacjami.',
    });
    return '$_temp0 Aktualizacja zajmie chwilę, a twoje karty i seria zostaną bez zmian.';
  }

  @override
  String get gateSoftLater => 'Później';

  @override
  String get gatePauseTitle => 'Astute robi sobie krótką przerwę';

  @override
  String get gatePauseLine =>
      'Naprawiamy coś za kulisami. Wszystkie twoje postępy są bezpieczne. Spróbuj ponownie za chwilę.';

  @override
  String get gatePauseTrying => 'Próbuję ponownie…';

  @override
  String get gatePauseStill =>
      'Wciąż przerwa. Spróbuj ponownie za kilka minut.';

  @override
  String purposeReadOrDoCount(int toDo, int toRead) {
    return 'Do zrobienia: $toDo, do przeczytania: $toRead';
  }

  @override
  String purposeShelfCount(int toDo, int toRead) {
    return '$toDo do zrobienia · $toRead do przeczytania';
  }

  @override
  String get purposeFilterToRead => 'Czytać';

  @override
  String get purposeFilterToDo => 'Robić';

  @override
  String purposeVerb(String verb) {
    String _temp0 = intl.Intl.selectLogic(verb, {
      'trueFalse': 'Prawda czy fałsz',
      'pick': 'Wybierz jedną',
      'typeNumber': 'Wpisz liczbę',
      'bet': 'Obstaw liczbę',
      'side': 'Wybierz stronę',
      'youFirst': 'Najpierw ty',
      'moveIt': 'Przesuń i patrz',
      'whatNext': 'Co będzie dalej?',
      'spotTrick': 'Znajdź sztuczkę',
      'drawIt': 'Narysuj to',
      'sortThem': 'Posortuj',
      'putInOrder': 'Ułóż po kolei',
      'holdIt': 'Przytrzymaj',
      'growSample': 'Powiększ próbę',
      'askWhy': 'Zapytaj dlaczego',
      'sayPlainly': 'Powiedz prościej',
      'pairUp': 'Połącz w pary',
      'followClues': 'Idź za tropem',
      'look': 'Po prostu patrz',
      'listen': 'Posłuchaj',
      'other': '$verb',
    });
    return '$_temp0';
  }

  @override
  String purposeVerbRead(int n) {
    return 'Czytaj · $n min';
  }

  @override
  String get purposeCommitNote =>
      'Odpowiedz tutaj, potem otwórz kartę i sprawdź się. Odpowiedź, przy której obstajesz, zostaje w pamięci dłużej.';

  @override
  String get purposeCommitTitle => 'Najpierw odpowiedz';

  @override
  String get purposeCommitLine => 'Powiedz, co myślisz, potem otwórz kartę';

  @override
  String get purposeInYourHeadLine => 'Liczba do policzenia w głowie';

  @override
  String get purposeInYourHead => 'W głowie';

  @override
  String get purposeMoveKicker => 'Ruch';

  @override
  String purposeMoveNew(int points) {
    return 'Nowy · +$points, gdy go opanujesz';
  }

  @override
  String purposeMoveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Częstość bazowa',
      'survivorship': 'Błąd przeżywalności',
      'regression': 'Regresja do średniej',
      'confirmation': 'Potwierdzenie',
      'anchoring': 'Kotwiczenie',
      'sampling': 'Próba',
      'confounding': 'Czynnik zakłócający',
      'counterfactual': 'W porównaniu z czym',
      'multipleComparisons': 'Wiele prób',
      'availability': 'Dostępność',
      'sunkCost': 'Koszty utopione',
      'conjunction': 'Koniunkcja',
      'conditional': 'Szanse warunkowe',
      'independence': 'Niezależność',
      'coincidence': 'Zbieg okoliczności',
      'exponential': 'Wzrost wykładniczy',
      'reflection': 'Szybka odpowiedź',
      'simpson': 'Sumy',
      'estimation': 'Szacowanie',
      'computation': 'Liczenie',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate':
          'Dokładność testu to nie prawdopodobieństwo, że to ciebie dotyczy',
      'survivorship': 'Dane, które masz, to dane, które przetrwały',
      'regression': 'Skrajności same wracają do średniej',
      'confirmation': 'Szukanie „tak” to nie test',
      'anchoring': 'Pierwsza podana liczba przesuwa każdą następną',
      'sampling': 'To, kto trafił do próby, decyduje, co może ona powiedzieć',
      'confounding': 'Może coś innego powoduje jedno i drugie',
      'counterfactual': 'Zmiana nic nie znaczy bez grupy kontrolnej',
      'multipleComparisons': 'Sprawdź dość rzeczy, a któraś przejdzie',
      'availability': 'Łatwe do wyobrażenia to nie to samo co częste',
      'sunkCost': 'Wydane to wydane; decydować można tylko o reszcie',
      'conjunction':
          'Szczegóły czynią historię wiarygodniejszą i mniej prawdopodobną',
      'conditional': 'To, co ci powiedziano, zmienia szanse',
      'independence': 'Przypadek nie ma pamięci',
      'coincidence': 'Rzadkie staje się częste, gdy prób jest wiele',
      'exponential': 'Nikt nie ma wyczucia podwajania',
      'reflection':
          'Odpowiedź, która przychodzi pierwsza, to ta do sprawdzenia',
      'simpson':
          'Całość może przechylać się tam, gdzie nie przechyla się żadna część',
      'estimation':
          'Rozbij to, na co nie ma odpowiedzi, na rzeczy do oszacowania',
      'computation': 'Zadanie, które naprawdę możesz skończyć',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveAsk(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Jak częste to było na początek?',
      'survivorship': 'Co nigdy nie trafiło do danych?',
      'regression': 'Czy to tylko skrajność, która wraca?',
      'confirmation': 'Co by pokazało, że się mylę?',
      'anchoring': 'Która liczba padła pierwsza?',
      'sampling': 'Kogo policzono?',
      'confounding': 'Co innego mogło spowodować jedno i drugie?',
      'counterfactual': 'W porównaniu z czym?',
      'multipleComparisons': 'Ile rzeczy sprawdzono?',
      'availability': 'Czy to częste, czy tylko łatwe do wyobrażenia?',
      'sunkCost': 'Co jeszcze jest do zdecydowania od teraz?',
      'conjunction': 'Czy każdy szczegół czyni to mniej prawdopodobnym?',
      'conditional': 'Co zmienia ta wiedza?',
      'independence': 'Czy poprzedni wynik zmienia następny?',
      'coincidence': 'Ile było okazji?',
      'exponential': 'Co się stanie, gdy znów się podwoi?',
      'reflection': 'Czy pierwsza odpowiedź jest dobra?',
      'simpson': 'Czy każda część przechyla się w tę samą stronę?',
      'estimation': 'Co mogę oszacować po drodze?',
      'computation': 'Czy mogę to policzyć krok po kroku?',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String get purposeStepAbove => 'Stopień wyżej';

  @override
  String get purposeStepAboveLine => 'Trudniejsze niż to, co zwykle czytasz';

  @override
  String purposeThinTitle(String subject) {
    return 'Najmniej czytane: $subject';
  }

  @override
  String purposeThinLine(int percent, String subject) {
    return 'Przeczytano $percent% działu $subject, najmniej ze wszystkich';
  }

  @override
  String get purposeOtherSide => 'Druga strona';

  @override
  String get purposeOtherSideLine =>
      'Strona wybrana. Oto najmocniejszy argument przeciw';

  @override
  String purposeYouSaid(String side) {
    return 'Twoja odpowiedź: $side';
  }

  @override
  String purposeCaseFor(String side) {
    return 'Argumenty za „$side”';
  }

  @override
  String get purposeMechanism => 'Mechanizm';

  @override
  String purposeMovingUpdated(String date) {
    return 'Zaktualizowano $date';
  }

  @override
  String get purposeMovingYears => 'Może się zmienić za kilka lat';

  @override
  String get purposeMovingMonths => 'Może się zmienić jeszcze w tym roku';

  @override
  String get purposeWhy => 'Aha, więc dlatego';

  @override
  String get purposeWhyLine => 'Jeden mechanizm, wyjaśniony, aż zaskoczy';

  @override
  String purposeWhyBand(int n) {
    return 'Dlaczego · $n min';
  }

  @override
  String get purposeMe => 'To ja';

  @override
  String get purposeMeLine => 'Rzeczy, które robisz, nie zauważając';

  @override
  String get purposeMeFooter => 'Zaznacz karty, w których się rozpoznajesz.';

  @override
  String purposeMeMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n karty oznaczone „To ja”.',
      many: '$n kart oznaczonych „To ja”.',
      few: '$n karty oznaczone „To ja”.',
      one: 'Jedna karta oznaczona „To ja”.',
    );
    return '$_temp0';
  }

  @override
  String get purposeAboutYou => 'Nowe dla mnie i o mnie';

  @override
  String get purposeAboutYouLine => 'Twoje ciało, twoje zdrowie, twoje szanse';

  @override
  String get purposeHeadline => 'W nagłówku';

  @override
  String get purposeHeadlineLine =>
      'Badania i twierdzenia, które brzmią lepiej, niż są';

  @override
  String get purposeTheClaim => 'Twierdzenie';

  @override
  String get purposeNumber => 'W liczbie';

  @override
  String get purposeNumberLine =>
      'Szanse i procenty, na które warto spojrzeć drugi raz';

  @override
  String get purposeOutOfWhat => 'Z ilu?';

  @override
  String get purposeOffer => 'W ofercie';

  @override
  String get purposeOfferLine => 'Ceny, okazje i to, kto naprawdę płaci';

  @override
  String get purposeArgument => 'W dyskusji';

  @override
  String get purposeArgumentLine => 'Gdzie rozumowanie się potyka';

  @override
  String purposeKeepHeading(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Jedno pytanie, które demaskuje większość z nich',
      '2': 'Dwa pytania, które demaskują większość z nich',
      '3': 'Trzy pytania, które demaskują większość z nich',
      '4': 'Cztery pytania, które demaskują większość z nich',
      '5': 'Pięć pytań, które demaskują większość z nich',
      'other': 'Pytania, które demaskują większość z nich ($n)',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Pieniądze',
      'work': 'Praca i czas',
      'clock': 'Czas',
      'body': 'Twoje ciało',
      'relationships': 'Relacje',
      'belief': 'W co wierzysz',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeQuestion(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Czy płacę za to, z czego naprawdę korzystam?',
      'work': 'Co ułatwiłoby mi jutro start?',
      'clock': 'Na co naprawdę idzie mój czas?',
      'body': 'Czy to, co wiem o swoim ciele, wciąż jest prawdą?',
      'relationships': 'Czego naprawdę potrzebują bliscy mi ludzie?',
      'belief': 'Na ile mam pewność i dlaczego?',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeChip(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Pieniądze',
      'work': 'Praca',
      'clock': 'Czas',
      'body': 'Ciało',
      'relationships': 'Relacje',
      'belief': 'W co wierzę',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get purposeLifeAsk => 'O czym chcesz lepszych pytań?';

  @override
  String get purposeLifeFooter =>
      'Wybierz dowolne, a karty na ten temat pojawią się tutaj.';

  @override
  String get purposeSpotTrick => 'Znajdź sztuczkę';

  @override
  String get purposeSpotTrickLine => 'Które pytanie by ją zdemaskowało?';

  @override
  String get purposePlayed => 'Twoje dzisiejsze gry';

  @override
  String get purposePlayedOff => 'pkt różnicy średnio';

  @override
  String get purposePlayedTricks => 'wykryte sztuczki';

  @override
  String get purposePlayedAnswered => 'odpowiedzi na półce';

  @override
  String get purposePlayedFooter =>
      'Odpowiedzi udzielone na półce liczą się w „Twojej podróży”, tak jak te z Dziś.';

  @override
  String purposeOf(int n, int of) {
    return '$n z $of';
  }

  @override
  String purposeSetRead(int n, int of) {
    return 'Przeczytane: $n z $of';
  }

  @override
  String purposeSetDone(int n) {
    return 'Przeczytane wszystkie ($n). Gdy półka wróci, dojdą nowe.';
  }

  @override
  String get purposeComplete => 'Ukończony';

  @override
  String get purposeStampsFooter =>
      'Każda przeczytana karta dokłada swój znaczek.';

  @override
  String get purposeSets => 'Twoje zestawy';

  @override
  String get purposeSetsLine =>
      'Czytanie się liczy. Nie musisz odpowiadać, by zapełnić zestaw.';

  @override
  String get purposeTomorrow => 'Jutro na półkach';

  @override
  String get purposeTomorrowLine =>
      'Półki zmieniają się codziennie. Te będą następne';

  @override
  String get purposeEnd => 'To koniec zakładki Odkrywaj';

  @override
  String get purposeEndLine => 'Do jutra';

  @override
  String get betsRangeTitle => 'Obstaw przedział';

  @override
  String get betsRangeLine => 'Im węższy, tym więcej płaci, jeśli masz rację';

  @override
  String betsRangeWidth(int w, int pts) {
    return '±$w · $pts pkt';
  }

  @override
  String get betsBet => 'Postaw';

  @override
  String betsInRange(int pts, String said) {
    return 'Trafione: +$pts pkt. To $said.';
  }

  @override
  String betsMissedRange(String said) {
    return 'Pudło: to $said.';
  }

  @override
  String get betsYourGuess => 'Twój typ';

  @override
  String get betsAnsweredAlready => 'Już odpowiedziana';

  @override
  String get betsOpenCard => 'Otwórz kartę';

  @override
  String betsWalletSays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Zostało ci dziś $n punktu',
      many: 'Zostało ci dziś $n punktów',
      few: 'Zostały ci dziś $n punkty',
      one: 'Został ci dziś 1 punkt',
    );
    return '$_temp0';
  }

  @override
  String get betsSlipTitle => 'Twój kupon';

  @override
  String betsSlipToday(String points) {
    return '$points dziś';
  }

  @override
  String get betsSlipEmpty =>
      'Jeszcze nie ma zakładów. Każdy, który postawisz, trafi tutaj.';

  @override
  String get betsSlipTipTwice =>
      'Obstawiaj wąsko, gdy jesteś pewien: płaci dwa razy więcej.';

  @override
  String get betsSlipTipThrice =>
      'Obstawiaj wąsko, gdy jesteś pewien: płaci trzy razy więcej.';

  @override
  String betsSlipTipTimes(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: 'Obstawiaj wąsko, gdy jesteś pewien: płaci $times razy więcej.',
      many: 'Obstawiaj wąsko, gdy jesteś pewien: płaci $times razy więcej.',
      few: 'Obstawiaj wąsko, gdy jesteś pewien: płaci $times razy więcej.',
      one: 'Obstawiaj wąsko, gdy jesteś pewien: płaci $times raz więcej.',
    );
    return '$_temp0';
  }

  @override
  String betsSlipNarrow(int right, int n) {
    return 'Wąskie zakłady trafione: $right z $n.';
  }

  @override
  String betsSlipSure(int right, int n, int pct) {
    return 'Trafione $right z $n, przy średniej pewności $pct%.';
  }

  @override
  String get betsRight => 'Dobrze';

  @override
  String get betsWrong => 'Źle';

  @override
  String betsOneIn(String n) {
    return '1 na $n';
  }

  @override
  String get betsOneInLabel => '1 na';

  @override
  String betsScore(int right, int steps) {
    return '$right z $steps';
  }

  @override
  String betsScoreSentence(int right, int steps) {
    return 'Trafione: $right z $steps.';
  }

  @override
  String get betsStakeTitle => 'Postaw zakład';

  @override
  String betsStakeLine(int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points punktu dziennie. Wygrasz, a stawka się podwoi',
      many: '$points punktów dziennie. Wygrasz, a stawka się podwoi',
      few: '$points punkty dziennie. Wygrasz, a stawka się podwoi',
      one: '$points punkt dziennie. Wygrasz, a stawka się podwoi',
    );
    return '$_temp0';
  }

  @override
  String get betsStakeLabel => 'Stawka';

  @override
  String betsBetN(int n) {
    return 'Postaw $n';
  }

  @override
  String get betsPickFirst => 'Najpierw wybierz';

  @override
  String get betsNotEnough => 'Za mało punktów';

  @override
  String betsWin(int n) {
    return 'Wygrywasz $n.';
  }

  @override
  String betsLose(int n) {
    return 'Tracisz $n.';
  }

  @override
  String betsYouWereSure(int pct) {
    return 'Byłeś pewien na $pct%.';
  }

  @override
  String get betsFriendTitle => 'Załóż się ze znajomym';

  @override
  String get betsFriendLine => 'Wyślij pytanie, a potem porównajcie swoje typy';

  @override
  String get betsFriendNote =>
      'Twój typ zostaje na twoim telefonie. Karta idzie razem z odpowiedzią, więc najpierw zapytaj o typ znajomego.';

  @override
  String betsFriendNoteSaid(String said) {
    return 'Twój typ to $said. Karta idzie razem z odpowiedzią, więc najpierw zapytaj o typ znajomego.';
  }

  @override
  String get betsFriendSend => 'Wyślij znajomemu';

  @override
  String get betsFriendCopy => 'Kopiuj pytanie';

  @override
  String get betsFriendCopied => 'Skopiowano pytanie';

  @override
  String get betsFriendAsk => 'Co obstawiasz?';

  @override
  String get betsNumberTitle => 'Twoja liczba';

  @override
  String get betsNumberLine =>
      'Ustaw ją, zablokuj i zobacz, jak bardzo się pomyliłeś';

  @override
  String get betsLock => 'Zatwierdź';

  @override
  String get betsSpotOn => 'Idealnie.';

  @override
  String betsCloseEnough(String by) {
    return 'Wystarczająco blisko: różnica $by.';
  }

  @override
  String betsOffBy(String by) {
    return 'Różnica: $by.';
  }

  @override
  String get betsYou => 'ty';

  @override
  String get betsAnswer => 'odpowiedź';

  @override
  String get betsBiggerTitle => 'Co jest większe?';

  @override
  String get betsBiggerLine => 'Dwie liczby do policzenia. Stuknij większą';

  @override
  String get betsTapIfBigger => 'Stuknij, jeśli większe';

  @override
  String get betsBiggerGotIt => 'Większe · trafione';

  @override
  String get betsBigger => 'Większe';

  @override
  String get betsYourPick => 'Twój wybór';

  @override
  String get betsOr => 'czy';

  @override
  String get betsBiggerFoot =>
      'Każda liczba to odpowiedź z jakiejś karty. Po wyborze stuknij jedną, by otworzyć jej kartę.';

  @override
  String betsBiggerScore(int right, int n) {
    return 'Trafione: $right z $n.';
  }

  @override
  String get betsCloserTitle => 'Coraz bliżej';

  @override
  String betsCloserLine(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Dwa kroki „więcej czy mniej”, by zbliżyć się do liczby',
      '3': 'Trzy kroki „więcej czy mniej”, by zbliżyć się do liczby',
      '4': 'Cztery kroki „więcej czy mniej”, by zbliżyć się do liczby',
      '5': 'Pięć kroków „więcej czy mniej”, by zbliżyć się do liczby',
      'other': '$steps kroków „więcej czy mniej”, by zbliżyć się do liczby',
    });
    return '$_temp0';
  }

  @override
  String betsCloserStart(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Dwa kroki, żeby się zbliżyć.',
      '3': 'Trzy kroki, żeby się zbliżyć.',
      '4': 'Cztery kroki, żeby się zbliżyć.',
      '5': 'Pięć kroków, żeby się zbliżyć.',
      'other': '$steps kroków, żeby się zbliżyć.',
    });
    return '$_temp0';
  }

  @override
  String betsMoreOrLess(String v) {
    return 'Więcej czy mniej niż $v?';
  }

  @override
  String betsStepOf(int at, int of) {
    return 'Krok $at z $of';
  }

  @override
  String get betsMore => 'Więcej';

  @override
  String get betsLess => 'Mniej';

  @override
  String betsCloserYesMore(String v) {
    return 'Dobrze: to więcej niż $v.';
  }

  @override
  String betsCloserYesLess(String v) {
    return 'Dobrze: to mniej niż $v.';
  }

  @override
  String betsCloserNoMore(String v) {
    return 'Źle: to więcej niż $v.';
  }

  @override
  String betsCloserNoLess(String v) {
    return 'Źle: to mniej niż $v.';
  }

  @override
  String betsCloserExact(String said) {
    return 'To dokładnie $said.';
  }

  @override
  String betsCloserDone(String said, int right, int steps) {
    return 'To $said. Trafione: $right z $steps.';
  }

  @override
  String get betsMagnitudeTitle => 'Rzędy wielkości';

  @override
  String get betsMagnitudeLine =>
      'Dziesięć, tysiąc czy milion? Wybierz wielkość';

  @override
  String get betsMagnitudeRight => 'Dobry rząd wielkości.';

  @override
  String betsMagnitudeOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Pomyłka o $n rzędu wielkości.',
      many: 'Pomyłka o $n rzędów wielkości.',
      few: 'Pomyłka o $n rzędy wielkości.',
      one: 'Pomyłka o 1 rząd wielkości.',
    );
    return '$_temp0';
  }

  @override
  String get betsDayTitle => 'Zakład dnia';

  @override
  String get betsDayLine =>
      'Zatwierdź swój typ i zobacz, jak bardzo się pomyliłeś';

  @override
  String get betsDayTag => 'Zakład dnia';

  @override
  String get betsDayTagSame => 'Zakład dnia · ten sam dla wszystkich';

  @override
  String get betsLockIn => 'Zatwierdź';

  @override
  String betsItIs(String said) {
    return 'To $said.';
  }

  @override
  String betsPointsOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Różnica $n punktu procentowego.',
      many: 'Różnica $n punktów procentowych.',
      few: 'Różnica $n punktów procentowych.',
      one: 'Różnica 1 punktu procentowego.',
      zero: 'Idealnie.',
    );
    return '$_temp0';
  }

  @override
  String screensQuoted(String text) {
    return '„$text”';
  }

  @override
  String get screensExpertTitle => 'Myśl jak ekspert';

  @override
  String get screensExpertLine =>
      'Pytanie, które każdy z nich zawsze zadaje, i karty, w których się przydaje';

  @override
  String get screensExpertStatistician => 'Statystyk';

  @override
  String get screensExpertStatisticianAs => 'Myśl jak statystyk';

  @override
  String get screensExpertStatisticianAsks => 'W porównaniu z czym i na ilu?';

  @override
  String get screensExpertEconomist => 'Ekonomista';

  @override
  String get screensExpertEconomistAs => 'Myśl jak ekonomista';

  @override
  String get screensExpertEconomistAsks => 'Kto płaci i z czego rezygnuje?';

  @override
  String get screensExpertHistorian => 'Historyk';

  @override
  String get screensExpertHistorianAs => 'Myśl jak historyk';

  @override
  String get screensExpertHistorianAsks => 'Co wtedy wiedziano?';

  @override
  String get screensExpertDoctor => 'Lekarz';

  @override
  String get screensExpertDoctorAs => 'Myśl jak lekarz';

  @override
  String get screensExpertDoctorAsks =>
      'Jak często to się zdarza i czym jeszcze może być?';

  @override
  String get screensExpertScientist => 'Naukowiec';

  @override
  String get screensExpertScientistAs => 'Myśl jak naukowiec';

  @override
  String get screensExpertScientistAsks =>
      'Skąd byśmy wiedzieli, że to nieprawda?';

  @override
  String get screensDotsTitle => 'Połącz kropki';

  @override
  String get screensDotsLine =>
      'Wybierz temat, by zobaczyć, gdzie łączy się z innymi';

  @override
  String screensDotsMeets(int subjects, int cards) {
    String _temp0 = intl.Intl.pluralLogic(
      subjects,
      locale: localeName,
      other: 'Łączy się z $subjects tematami',
      many: 'Łączy się z $subjects tematami',
      few: 'Łączy się z $subjects tematami',
      one: 'Łączy się z 1 tematem',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'w $cards kartach',
      many: 'w $cards kartach',
      few: 'w $cards kartach',
      one: 'w 1 karcie',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get screensDotsWhere => 'Gdzie się łączą';

  @override
  String get screensDotsWhereLine => 'Jedno pytanie, dwa spojrzenia';

  @override
  String get screensAskTitle => 'Co chcesz zrozumieć?';

  @override
  String get screensAskHint => 'Zapytaj o cokolwiek albo wpisz słowo';

  @override
  String get screensAskTry => 'Spróbuj';

  @override
  String get screensAskClear => 'Wyczyść pytanie';

  @override
  String screensAskFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Odpowiada $n karty',
      many: 'Odpowiada $n kart',
      few: 'Odpowiadają $n karty',
      one: 'Odpowiada 1 karta',
    );
    return '$_temp0';
  }

  @override
  String get screensAskNone => 'Nie ma jeszcze karty na ten temat';

  @override
  String get screensAskNoneLine =>
      'Zachowaj pytanie. Gdy jakaś karta na nie odpowie, znajdziesz ją tutaj, pod pytaniem.';

  @override
  String get screensAskKeep => 'Zachowaj pytanie';

  @override
  String get screensAskKept => 'Zachowane';

  @override
  String get screensAskedTitle => 'Twoje pytania';

  @override
  String get screensAskedLine => 'I karty, które na nie odpowiedziały';

  @override
  String get screensAskedAnswered => 'Odpowiedź';

  @override
  String get screensAskedWaiting =>
      'Żadna karta jeszcze na nie nie odpowiada. Gdy się pojawi, będzie tutaj.';

  @override
  String get screensAskedForget => 'Zapomnij to pytanie';

  @override
  String get screensAskedForgotten => 'Pytanie zapomniane';

  @override
  String get screensWhyTitle => 'Pytaj dalej: dlaczego?';

  @override
  String get screensWhyLine => 'Każda odpowiedź rodzi kolejne pytanie';

  @override
  String get screensWhyAsk => 'Dlaczego?';

  @override
  String screensWhyBottom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n poziomu w głąb.',
      many: '$n poziomów w głąb.',
      few: '$n poziomy w głąb.',
      one: '1 poziom w głąb.',
    );
    return '$_temp0 Głębiej się nie da.';
  }

  @override
  String get screensWhyAgain => 'Zacznij od nowa';

  @override
  String get screensWhyHoles => 'Więcej króliczych nor';

  @override
  String get screensWhyHolesLine => 'Każda schodzi kilka poziomów w głąb';

  @override
  String screensWhyCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n poziomu',
      many: '$n poziomów',
      few: '$n poziomy',
      one: '1 poziom',
    );
    return '$_temp0';
  }

  @override
  String get screensWhyDeeper => 'Głębiej';

  @override
  String screensWhySource(String source) {
    return 'Źródło: $source';
  }

  @override
  String screensWhyDepth(int at, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      at,
      locale: localeName,
      other: '$at poziomu',
      many: '$at poziomów',
      few: '$at poziomy',
      one: '1 poziom',
    );
    return '$_temp0 z $of';
  }

  @override
  String get screensTimeTitle => 'Przez wieki';

  @override
  String get screensTimeLine =>
      'Epoka po epoce, aż do tego roku. Przeciągnij, by podróżować';

  @override
  String get screensTimeCaption =>
      'Lata temu. Każda kreska sięga dziesięć razy dalej wstecz.';

  @override
  String get screensTimeNow => 'Dziś';

  @override
  String get screensTimeEarlier => 'Dalej wstecz';

  @override
  String get screensTimeLater => 'Bliżej dziś';

  @override
  String get screensEraAncient => 'Świat starożytny';

  @override
  String get screensEraAncientWhen => 'Przed rokiem 500';

  @override
  String get screensEraMedieval => 'Średniowiecze';

  @override
  String get screensEraMedievalWhen => 'Od 500 do 1500';

  @override
  String get screensEraEarlyModern => 'Wczesna nowożytność';

  @override
  String get screensEraEarlyModernWhen => 'Od 1500 do 1800';

  @override
  String get screensEraNineteenth => 'Wiek XIX';

  @override
  String get screensEraNineteenthWhen => 'Od 1800 do 1900';

  @override
  String get screensEraTwentieth => 'Ubiegły wiek';

  @override
  String get screensEraTwentiethWhen => 'Od 1900 do 2000';

  @override
  String get screensEraRecent => 'Ten wiek';

  @override
  String get screensEraRecentWhen => 'Od 2000 roku';

  @override
  String get screensMindTitle => 'Zmień zdanie';

  @override
  String get screensMindLine =>
      'Powiedz, co myślisz, zanim przeczytasz, i jeszcze raz potem';

  @override
  String get screensMindClaim => 'Twierdzenie';

  @override
  String get screensMindBefore => 'Przed lekturą';

  @override
  String get screensMindTap => 'Zaznacz swoje stanowisko';

  @override
  String get screensMindKnow => 'Co wiemy';

  @override
  String get screensMindNow => 'A teraz?';

  @override
  String get screensMindAgain => 'Zaznacz jeszcze raz';

  @override
  String screensMindLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '0': 'Zdecydowanie się nie zgadzam',
      '1': 'Nie zgadzam się',
      '2': 'Nie wiem',
      '3': 'Zgadzam się',
      'other': 'Zdecydowanie się zgadzam',
    });
    return '$_temp0';
  }

  @override
  String screensMindToward(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kroku bliżej dowodów.',
      many: '$n kroków bliżej dowodów.',
      few: '$n kroki bliżej dowodów.',
      one: '1 krok bliżej dowodów.',
    );
    return '$_temp0';
  }

  @override
  String get screensMindSame =>
      'Tak jak wcześniej. Jedna karta to tylko jedna karta.';

  @override
  String get screensMindAlready =>
      'Twoje zdanie od początku zgadzało się z dowodami.';

  @override
  String get screensMindAway =>
      'Twoje zdanie oddaliło się od dowodów. Warto przeczytać jeszcze raz.';

  @override
  String get screensMindFirst =>
      'Najpierw powiedz, co myślisz. Jedno dotknięcie, przed lekturą.';

  @override
  String screensMindChanged(int changed, int total) {
    return 'Zmiana zdania: $changed z $total.';
  }

  @override
  String get screensMindFoot =>
      'Zmienione zdanie to karta, która zrobiła swoje.';

  @override
  String get screensSayTitle => 'Powiedz to dziś wieczorem';

  @override
  String get screensSayLine =>
      'Jedno zdanie na kolację. Dotknij, gdy już je powiesz';

  @override
  String get screensSayTonight => 'Zdanie na dziś wieczór';

  @override
  String get screensSaySaid => 'Powiedziane';

  @override
  String get screensSayDone => 'Już powiedziane';

  @override
  String screensSayWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'W tym tygodniu $n powiedzianego zdania.',
      many: 'W tym tygodniu $n powiedzianych zdań.',
      few: 'W tym tygodniu $n powiedziane zdania.',
      one: 'W tym tygodniu 1 powiedziane zdanie.',
      zero: 'W tym tygodniu jeszcze nic.',
    );
    return '$_temp0';
  }

  @override
  String get screensSayCounts =>
      'Każde powiedziane zdanie liczy się też w Top tygodnia.';

  @override
  String get screensFrontName => 'The Astute';

  @override
  String get screensFrontEdition => 'Dzisiejsze wydanie';

  @override
  String get screensFrontSame => 'Takie samo dla wszystkich';

  @override
  String get screensFrontLead => 'Temat dnia';

  @override
  String get screensFrontNumbers => 'W liczbach';

  @override
  String get screensFrontCorrections => 'Sprostowania';

  @override
  String get screensFrontPuzzle => 'Łamigłówka dnia';

  @override
  String get screensFrontEnd => 'To całe dzisiejsze wydanie';

  @override
  String get screensFrontTomorrow => 'Jutrzejsze ukaże się rano';

  @override
  String exploreDayRead(int read, int of) {
    return 'Dziś: przeczytane $read z $of';
  }

  @override
  String exploreDayLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'zostało $n',
      many: 'zostało $n',
      few: 'zostały $n',
      one: 'została 1',
    );
    return '$_temp0';
  }

  @override
  String get exploreDayDone => 'wszystkie przeczytane';

  @override
  String get exploreDayOpen => 'Przejdź do dzisiejszych kart';

  @override
  String get exploreGameNone => 'Na razie nie ma tu w co grać. Wróć jutro.';

  @override
  String get challengesTitle => 'Wyzwania';

  @override
  String get challengesLine =>
      'Krótkie ćwiczenia z oceniania i szacowania, po kilka minut każde.';

  @override
  String challengesPage(int n, int of) {
    return 'Strona $n z $of';
  }

  @override
  String get gamePlay => 'Rozpocznij';

  @override
  String get sixtyRules =>
      'Osiem twierdzeń, prawda czy fałsz, w minutę. Mierzy, jak dobrze oceniasz w pośpiechu, a tak właśnie oceniamy większość tego, co czytamy.';

  @override
  String get sixtyReview => 'Osiem twierdzeń';

  @override
  String get gameRight => 'Dobrze';

  @override
  String get gameWrong => 'Źle';

  @override
  String get gameUnanswered => 'Bez odpowiedzi';

  @override
  String get gameNext => 'Następne wyzwanie';

  @override
  String sixtyShareHead(String date) {
    return 'Astute · Sześćdziesiąt sekund · $date';
  }

  @override
  String sixtyShareScore(int n, int of, int s) {
    return '$n z $of dobrze · $s s';
  }

  @override
  String sixtySecondsLeftLabel(int s) {
    String _temp0 = intl.Intl.pluralLogic(
      s,
      locale: localeName,
      other: 'Zostało $s sekundy',
      many: 'Zostało $s sekund',
      few: 'Zostały $s sekundy',
      one: 'Została 1 sekunda',
    );
    return '$_temp0';
  }

  @override
  String get gameReview => 'Karty';

  @override
  String get gameTomorrow => 'Nowa runda jutro';

  @override
  String get gameContinue => 'Kontynuuj';

  @override
  String gameShareHead(String game, String date) {
    return 'Astute · $game · $date';
  }

  @override
  String gameShareScore(int n, int of) {
    return '$n z $of dobrze';
  }

  @override
  String gameCardsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n karty dziś',
      many: '$n kart dziś',
      few: '$n karty dziś',
      one: '1 karta dziś',
    );
    return '$_temp0';
  }

  @override
  String get gameAllRight => 'Wszystko dobrze.';

  @override
  String gamePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punktu',
      many: '$n punktów',
      few: '$n punkty',
      one: '1 punkt',
    );
    return '$_temp0';
  }

  @override
  String get gameSeeResult => 'Zobacz wynik';

  @override
  String get gameNextCard => 'Dalej';

  @override
  String get spotOnce => 'Jeden wybór dziennie';

  @override
  String get spotGotIt => 'Fałszywe znalezione.';

  @override
  String get spotMissedIt => 'Nie to: to prawda.';

  @override
  String get tfRules =>
      'Twierdzenia, przy których większość się myli. Powiedz: prawda czy fałsz, a potem przeczytaj dlaczego. Mierzy osąd: odróżnianie tego, co prawdziwe, od tego, co tylko wydaje się oczywiste.';

  @override
  String get inOrderTitle => 'Po kolei';

  @override
  String get inOrderRules =>
      'Cztery chwile z kart, bez roku, do ułożenia w kolejności, w jakiej się wydarzyły. Mierzy wyczucie chronologii, pierwszy sprawdzian każdego wyjaśnienia: przyczyna poprzedza skutek.';

  @override
  String get inOrderFirst => 'Stuknij chwilę, która była pierwsza.';

  @override
  String get inOrderNext => 'Teraz tę, która była następna.';

  @override
  String get inOrderReady => 'Wszystko ułożone.';

  @override
  String get inOrderCheck => 'Sprawdź kolejność';

  @override
  String inOrderPlaced(int n) {
    return 'Na miejscu $n';
  }

  @override
  String inOrderYours(int n) {
    return 'Twoje miejsce: $n';
  }

  @override
  String get inOrderPerfect => 'Wszystko na swoim miejscu.';

  @override
  String get timeGap => 'brakujący rok';

  @override
  String get whatYearTitle => 'Który rok?';

  @override
  String get whatYearRules =>
      'Trzy chwile, bez roku. Ustaw rok każdej: im bliżej, tym więcej punktów, do dziesięciu. Mierzy wyczucie tego, kiedy coś się wydarzyło.';

  @override
  String whatYearPoints(int n, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      of,
      locale: localeName,
      other: '$of punktu',
      many: '$of punktów',
      few: '$of punktów',
      one: '$of punktu',
    );
    return '$n z $_temp0';
  }

  @override
  String get whatYearPerfect => 'Każdy rok co do joty.';

  @override
  String whatYearOffInAll(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Łącznie pomyłka o $n roku.',
      many: 'Łącznie pomyłka o $n lat.',
      few: 'Łącznie pomyłka o $n lata.',
      one: 'Łącznie pomyłka o 1 rok.',
    );
    return '$_temp0';
  }

  @override
  String whatYearSaid(String guess, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Twoja odpowiedź: $guess · $points punktu',
      many: 'Twoja odpowiedź: $guess · $points punktów',
      few: 'Twoja odpowiedź: $guess · $points punkty',
      one: 'Twoja odpowiedź: $guess · 1 punkt',
    );
    return '$_temp0';
  }

  @override
  String whatYearOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Pomyłka o $n roku',
      many: 'Pomyłka o $n lat',
      few: 'Pomyłka o $n lata',
      one: 'Pomyłka o 1 rok',
    );
    return '$_temp0';
  }

  @override
  String whatYearEarlier(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n roku wcześniej',
      many: '$n lat wcześniej',
      few: '$n lata wcześniej',
      one: '1 rok wcześniej',
    );
    return '$_temp0';
  }

  @override
  String whatYearLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n roku później',
      many: '$n lat później',
      few: '$n lata później',
      one: '1 rok później',
    );
    return '$_temp0';
  }

  @override
  String get whatYearDial => 'Rok';

  @override
  String get beforeAfterTitle => 'Przed czy po?';

  @override
  String get beforeAfterRules =>
      'Sześć chwil, jedna po drugiej. Powiedz, czy każda wydarzyła się przed, czy po tej wyżej. Mierzy wyczucie kolejności.';

  @override
  String get beforeAfterBefore => 'Przed';

  @override
  String get beforeAfterAfter => 'Po';

  @override
  String beforeAfterAsk(String year) {
    return 'Przed czy po $year?';
  }

  @override
  String beforeAfterSaidBefore(String year) {
    return 'Twoja odpowiedź: przed $year';
  }

  @override
  String beforeAfterSaidAfter(String year) {
    return 'Twoja odpowiedź: po $year';
  }

  @override
  String get beforeAfterStart => 'Od tego się zaczęło';

  @override
  String get beforeAfterPerfect => 'Ani jednej pomyłki.';

  @override
  String biggerPairsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pary dziś',
      many: '$n par dziś',
      few: '$n pary dziś',
      one: '1 para dziś',
    );
    return '$_temp0';
  }

  @override
  String get sixtySkill => 'Intuicja';

  @override
  String get spotSkill => 'Przenikliwość';

  @override
  String get tfSkill => 'Osąd';

  @override
  String get biggerSkill => 'Proporcja';

  @override
  String get closerSkill => 'Szacowanie';

  @override
  String get magnitudeSkill => 'Skala';

  @override
  String get rangeSkill => 'Kalibracja';

  @override
  String get stakeSkill => 'Przekonanie';

  @override
  String get numberSkill => 'Precyzja';

  @override
  String get inOrderSkill => 'Chronologia';

  @override
  String get whatYearSkill => 'Datowanie';

  @override
  String get beforeAfterSkill => 'Kolejność';

  @override
  String get sixtyAsks => 'Osiem twierdzeń na czas.';

  @override
  String get spotAsks => 'Cztery twierdzenia, jedno fałszywe.';

  @override
  String get tfAsks => 'Twierdzenia, w których myli się większość.';

  @override
  String get biggerAsks => 'Dwie liczby. Która jest większa?';

  @override
  String get closerAsks => 'Zbliż się do liczby krok po kroku.';

  @override
  String get magnitudeAsks => 'Znajdź właściwą potęgę dziesięciu.';

  @override
  String get rangeAsks => 'Przedział tak szeroki, jak trzeba.';

  @override
  String get stakeAsks => 'Postaw punkty według swojej pewności.';

  @override
  String get numberAsks => 'Zdecyduj się na jedną liczbę.';

  @override
  String get inOrderAsks => 'Cztery chwile, od najwcześniejszej.';

  @override
  String get whatYearAsks => 'Umieść chwilę w jej roku.';

  @override
  String get beforeAfterAsks => 'Każda chwila wobec poprzedniej.';

  @override
  String get challengeBest => 'Rekord';

  @override
  String get challengeToday => 'Dziś';

  @override
  String get challengeAccuracy => 'Trafność';

  @override
  String get challengeTime => 'Czas';

  @override
  String challengeSeconds(int s) {
    return '$s s';
  }

  @override
  String get challengePersonalBest => 'Rekord osobisty';

  @override
  String challengeAboveChance(int n, int of) {
    return 'Powyżej przypadku: samo zgadywanie daje średnio $n z $of.';
  }

  @override
  String challengeAtChance(int n, int of) {
    return 'Na poziomie przypadku: samo zgadywanie daje średnio $n z $of.';
  }

  @override
  String challengeBelowChance(int n, int of) {
    return 'Poniżej przypadku: samo zgadywanie daje średnio $n z $of.';
  }

  @override
  String sixtyUnanswered(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Czas minął, $n twierdzenia zostało bez odpowiedzi.',
      many: 'Czas minął, $n twierdzeń zostało bez odpowiedzi.',
      few: 'Czas minął, $n twierdzenia zostały bez odpowiedzi.',
      one: 'Czas minął, jedno twierdzenie zostało bez odpowiedzi.',
    );
    return '$_temp0';
  }

  @override
  String get challengeAgain => 'Jeszcze raz';

  @override
  String get spotRules =>
      'Cztery twierdzenia: trzy są prawdziwe, jedno fałszywe. Znajdź fałszywe. Mierzy, jak dobrze odróżniasz twierdzenie uzasadnione od takiego, które tylko brzmi przekonująco.';

  @override
  String get spotAsk => 'Stuknij twierdzenie, które uważasz za fałszywe.';

  @override
  String get biggerRules =>
      'Dwie liczby, każda to odpowiedź na pytanie z karty. Stuknij tę, która według ciebie jest większa. Mierzy wyczucie proporcji.';

  @override
  String get biggerAsk => 'Stuknij kartę z większą odpowiedzią.';

  @override
  String biggerRight(String big, String small) {
    return 'Dobrze: $big to więcej niż $small.';
  }

  @override
  String biggerWrong(String big, String small) {
    return 'Źle: $big to więcej niż $small.';
  }

  @override
  String get closerRules =>
      'Zbliżaj się do odsetka krok po kroku: za każdym razem powiedz, czy jest powyżej, czy poniżej środka tego, co zostało. Mierzy umiejętność szacowania.';

  @override
  String closerDoneSteps(String said, int right, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps kroku',
      many: '$steps kroków',
      few: '$steps kroków',
      one: '$steps kroku',
    );
    return 'To $said: dobrze w $right z $_temp0.';
  }

  @override
  String closerExactSteps(String said, int right, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps kroku',
      many: '$steps kroków',
      few: '$steps kroków',
      one: '$steps kroku',
    );
    return 'To dokładnie $said: dobrze w $right z $_temp0.';
  }

  @override
  String closerStepsRight(int right, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps kroku',
      many: '$steps kroków',
      few: '$steps kroków',
      one: '$steps kroku',
    );
    return 'Dobrze w $right z $_temp0.';
  }

  @override
  String get magnitudeRules =>
      'Dziesięć, tysiąc czy milion? Wybierz potęgę dziesięciu najbliższą odpowiedzi. Mierzy wyczucie skali, które liczy się bardziej niż dokładne cyfry.';

  @override
  String get rangeRules =>
      'Ustaw swoje oszacowanie, a potem przedział wokół niego: im węższy, tym więcej daje, jeśli odpowiedź w nim wypadnie. Mierzy kalibrację: wiedzę o tym, ile wiesz.';

  @override
  String rangeOption(int w, int pts) {
    return '±$w · daje $pts';
  }

  @override
  String rangeIn(String said, int pts) {
    String _temp0 = intl.Intl.pluralLogic(
      pts,
      locale: localeName,
      other: 'To $said: w twoim przedziale, +$pts punktu.',
      many: 'To $said: w twoim przedziale, +$pts punktów.',
      few: 'To $said: w twoim przedziale, +$pts punkty.',
      one: 'To $said: w twoim przedziale, +1 punkt.',
    );
    return '$_temp0';
  }

  @override
  String rangeOut(String said) {
    return 'To $said: poza twoim przedziałem.';
  }

  @override
  String stakeRules(int points) {
    return 'Wybierz odpowiedź i postaw na nią punkty, z $points na dzień: jeśli masz rację, stawka się podwaja; jeśli nie, przepada. Mierzy przekonanie: stawianie na to, co wiesz, i tylko na to.';
  }

  @override
  String stakeWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Dobrze: wygrywasz $n punktu.',
      many: 'Dobrze: wygrywasz $n punktów.',
      few: 'Dobrze: wygrywasz $n punkty.',
      one: 'Dobrze: wygrywasz 1 punkt.',
    );
    return '$_temp0';
  }

  @override
  String stakeLost(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Źle: tracisz $n punktu.',
      many: 'Źle: tracisz $n punktów.',
      few: 'Źle: tracisz $n punkty.',
      one: 'Źle: tracisz 1 punkt.',
    );
    return '$_temp0';
  }

  @override
  String get numberRules =>
      'Ustaw przyciskami jedną liczbę i zatwierdź ją. Mierzy precyzję: jak blisko jesteś, gdy musisz postawić na jedną liczbę.';

  @override
  String tfRightIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Dobrze: to prawda.',
      'other': 'Dobrze: to fałsz.',
    });
    return '$_temp0';
  }

  @override
  String tfWrongIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Źle: to prawda.',
      'other': 'Źle: to fałsz.',
    });
    return '$_temp0';
  }

  @override
  String inOrderTold(int n, int of) {
    return '$n z $of na właściwym miejscu.';
  }

  @override
  String get whatYearYours => 'Twój rok';

  @override
  String get whatYearExactly => 'Dokładnie ten rok';

  @override
  String beforeAfterRight(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Dobrze: to był rok $year, przed $above.',
      'other': 'Dobrze: to był rok $year, po $above.',
    });
    return '$_temp0';
  }

  @override
  String beforeAfterWrong(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Źle: to był rok $year, przed $above.',
      'other': 'Źle: to był rok $year, po $above.',
    });
    return '$_temp0';
  }

  @override
  String get challengeAnswer => 'Odpowiedź';

  @override
  String get challengeYouSaid => 'Twoja odpowiedź';

  @override
  String get challengePoints => 'Punkty';

  @override
  String get challengeThisRound => 'Ta runda';

  @override
  String get challengeLeftToday => 'Zostało dziś';

  @override
  String exploreSubjectLevel(String subject, int n) {
    return '$subject, poziom $n';
  }

  @override
  String exploreBecauseSaved(String question) {
    return 'Podobne do zachowanej: „$question”';
  }

  @override
  String get todaySeeAgain => 'Zobacz znowu';

  @override
  String get todaySeeAgainHint =>
      'Dzisiejsze karty jeszcze raz, na pełnym ekranie, od pierwszej';

  @override
  String get yourFiveFromToday => 'Twoja dzisiejsza piątka';

  @override
  String get dayMomentTitle => 'Dzień ukończony.';

  @override
  String get dayMomentLater => 'Później';

  @override
  String get yourDayCard => 'Twój dzień';

  @override
  String get tuneTitle => 'Dostrój swój miks';

  @override
  String get tuneEntryLine => 'Ile każdego tematu i które jego części';

  @override
  String get tuneLearned =>
      'Już przesunięte przez polubione i odrzucone karty. Przesuń, aby to zmienić.';

  @override
  String get tuneFresh => 'Przesuń temat, aby widzieć go więcej lub mniej.';

  @override
  String get tuneHowMuch => 'Ile każdego';

  @override
  String get tuneInsideLine =>
      'Części, które najbardziej Ci się podobały, są pierwsze. Stuknij, by pominąć, przytrzymaj, by zajrzeć do środka.';

  @override
  String get tuneSave => 'Zapisz';

  @override
  String get tuneHoldHint =>
      'Przytrzymaj gatunek, żeby otworzyć mniejsze tematy w środku';

  @override
  String get shareDayTitle => 'Udostępnij swój dzień';

  @override
  String get shareDayRead => 'Pięć kart, przeczytane';

  @override
  String get shareDayTurn => 'Pięć kart dziennie. Twoja kolej.';

  @override
  String shareDaySure(int n) {
    return 'pewność $n%';
  }

  @override
  String get shareDayHeadline => 'Dzisiejsza piątka';

  @override
  String get shareFormatCover => 'Okładka';

  @override
  String get shareFormatList => 'Lista';

  @override
  String get shareFormatStory => 'Relacja';

  @override
  String crowdGotRight(int n) {
    return '$n% czytelników odpowiedziało dobrze';
  }

  @override
  String crowdGotWrong(int n) {
    return '$n% czytelników też się pomyliło';
  }

  @override
  String get challengeFriend => 'Rzuć wyzwanie znajomemu';

  @override
  String get challengeLine => 'Dasz radę z tą?';

  @override
  String pathFree(int n) {
    return '$n za darmo';
  }

  @override
  String pathMoreTitle(int n) {
    return 'Jeszcze $n w tym kursie.';
  }

  @override
  String get pathMoreLine =>
      'Każdy kurs w całości, od najłatwiejszej karty do najtrudniejszej, i co tydzień nowy rząd.';

  @override
  String get pathMoreGo => 'Czytaj cały kurs';

  @override
  String get paywallPathsTitle => 'Każdy kurs, w całości.';

  @override
  String get paywallPathsMark => 'w całości.';

  @override
  String get paywallPathsLine =>
      'Pierwszy kurs jest za darmo, cały. Z Astute+ wszystkie.';

  @override
  String get widgetAskTitle => 'Pierwsza karta jutra na ekranie głównym.';

  @override
  String get widgetAskLine =>
      'Co rano nowa karta bez otwierania aplikacji, a obok twoja seria.';

  @override
  String get widgetAskStepHold =>
      'Przytrzymaj puste miejsce na ekranie głównym.';

  @override
  String get widgetAskStepAppleAdd => 'Stuknij Edytuj, a potem Dodaj widżet.';

  @override
  String get widgetAskStepApplePick =>
      'Znajdź Astute, wybierz rozmiar i stuknij Dodaj widżet.';

  @override
  String get widgetAskStepAndroidAdd => 'Stuknij Widżety.';

  @override
  String get widgetAskStepAndroidPick =>
      'Znajdź Astute, przytrzymaj widżet i przeciągnij go na miejsce.';

  @override
  String get widgetAskLockScreen =>
      'Także na ekranie blokady: przytrzymaj go i stuknij Dostosuj.';

  @override
  String get widgetAskPin => 'Dodaj do ekranu głównego';

  @override
  String get widgetAskGotIt => 'Jasne';

  @override
  String get widgetAskNotNow => 'Nie teraz';

  @override
  String pathCardOf(int n, int total) {
    return 'Karta $n z $total';
  }

  @override
  String get pathDoorNext => 'Dalej w kursie';

  @override
  String get shareSendCard => 'Wyślij kartę';

  @override
  String get shareAsImage => 'Jako obraz';

  @override
  String get shareCopyLink => 'Kopiuj link';

  @override
  String get shareTargetMessages => 'Wiadomości';

  @override
  String get shareCopied => 'Skopiowano';

  @override
  String get shareAnswerNote =>
      'Twój znajomy najpierw widzi pytanie. Odpowiedź jest o jedno stuknięcie dalej, na stronie karty.';

  @override
  String get shareWhichSide => 'Po której jesteś stronie?';

  @override
  String get rereadRight => 'Za pierwszym razem trafiłeś.';

  @override
  String get rereadWrong => 'Za pierwszym razem się pomyliłeś.';

  @override
  String betsDayShareLine(int off) {
    String _temp0 = intl.Intl.pluralLogic(
      off,
      locale: localeName,
      other: 'pomyliłem się o $off punktu',
      many: 'pomyliłem się o $off punktów',
      few: 'pomyliłem się o $off punkty',
      one: 'pomyliłem się o 1 punkt',
      zero: 'trafiłem w punkt',
    );
    return 'Zakład dnia w Astute: $_temp0. Zrobisz to lepiej?';
  }

  @override
  String get playTheCard => 'Zagraj kartą';

  @override
  String get openTheCard => 'Otwórz kartę';

  @override
  String get perkPathsTitle => 'Każdy kurs, w całości';

  @override
  String get perkPathsLine =>
      'Pierwszy kurs jest za darmo, cały. Z Astute+ wszystkie.';

  @override
  String get journeyStrongest => 'Najmocniejsza';

  @override
  String get journeyMostMissed => 'Najczęściej mylona';

  @override
  String journeyRightShare(String pct) {
    return '$pct dobrze';
  }

  @override
  String get journeyChangedMind => 'Zmiana zdania';

  @override
  String get journeyNewToYou => 'Nowe dla ciebie';

  @override
  String journeyReactedOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'z $n karty, które pytały',
      many: 'z $n kart, które pytały',
      few: 'z $n kart, które pytały',
      one: 'z 1 karty, która pytała',
    );
    return '$_temp0';
  }

  @override
  String journeyKnewAlready(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n już znasz',
      one: '1 już znasz',
    );
    return '$_temp0';
  }

  @override
  String get storyLabTitle => 'Twoja podróż jako historia';

  @override
  String get storyLabNote => 'Nowa wersja · w testach, tylko TestFlight';

  @override
  String get storyChapterWeek => 'Ten tydzień';

  @override
  String get storyChapterWhere => 'Gdzie jesteś';

  @override
  String get storyChapterReason => 'Jak rozumujesz';

  @override
  String get storyChapterPractice => 'Ćwicz';

  @override
  String get storyChapterStory => 'Twoja historia';

  @override
  String get journeyChapterKnow => 'Co wiesz';

  @override
  String get journeyChapterHabits => 'Twoje nawyki';

  @override
  String get journeyChapterCoach => 'Notatka o tobie';

  @override
  String get coachTeaser =>
      'Jak rozumujesz w tym tygodniu, opisane przez AI, gdy o to poprosisz: co poszło dobrze, na jaką pułapkę uważać i czego spróbować dalej.';

  @override
  String get coachRead => 'Przeczytaj notatkę z tego tygodnia';

  @override
  String storyHeadlineSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'W odpowiedziach udzielonych z pewnością trafiasz $n razy na 10.',
      many: 'W odpowiedziach udzielonych z pewnością trafiasz $n razy na 10.',
      few: 'W odpowiedziach udzielonych z pewnością trafiasz $n razy na 10.',
      one: 'W odpowiedziach udzielonych z pewnością trafiasz 1 raz na 10.',
    );
    return '$_temp0';
  }

  @override
  String get storyBetter => 'Lepiej niż w zeszłym tygodniu.';

  @override
  String get storyWorse => 'Trochę słabiej niż w zeszłym tygodniu.';

  @override
  String storyHeadlineStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dnia z rzędu. Nie zgub wątku.',
      many: '$n dni z rzędu. Nie zgub wątku.',
      few: '$n dni z rzędu. Nie zgub wątku.',
      one: '$n dzień z rzędu. Nie zgub wątku.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineStrong(String subject, String pct) {
    return 'W dziedzinie $subject masz rację w $pct przypadków.';
  }

  @override
  String storyHeadlineRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n przeczytanej karty. Tu zaczyna się podróż.',
      many: '$n przeczytanych kart. Tu zaczyna się podróż.',
      few: '$n przeczytane karty. Tu zaczyna się podróż.',
      one: 'Jedna przeczytana karta. Tu zaczyna się podróż.',
      zero: 'Twoja pierwsza karta czeka.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadWeek(int n, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n przeczytanej karty',
      many: '$n przeczytanych kart',
      few: '$n przeczytane karty',
      one: 'Jedna przeczytana karta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      week,
      locale: localeName,
      other: '$week w tym tygodniu.',
      one: 'jedna w tym tygodniu.',
      zero: 'w tym tygodniu jeszcze żadna.',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String storyHeadlineReadAllWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n przeczytanej karty, wszystkie w tym tygodniu.',
      many: '$n przeczytanych kart, wszystkie w tym tygodniu.',
      few: '$n przeczytane karty, wszystkie w tym tygodniu.',
      one: 'Na razie jedna przeczytana karta.',
    );
    return '$_temp0';
  }

  @override
  String storySaidRight(String sure, String right) {
    return 'Twoja pewność: $sure. Masz rację w $right przypadków.';
  }

  @override
  String storySaidRightToGo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jeszcze $n odpowiedzi z pewnością i zostanie to zmierzone.',
      many: 'Jeszcze $n odpowiedzi z pewnością i zostanie to zmierzone.',
      few: 'Jeszcze $n odpowiedzi z pewnością i zostanie to zmierzone.',
      one: 'Jeszcze jedna odpowiedź z pewnością i zostanie to zmierzone.',
    );
    return '$_temp0';
  }

  @override
  String storyOverconfident(String subject, int points) {
    return 'Gdzie ufasz sobie za bardzo: $subject, o $points pkt.';
  }

  @override
  String get storyUnlock => 'Zobacz z Astute+';

  @override
  String storyPracticeMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Te $n, w których pewność zawiodła',
      many: 'Tych $n, w których pewność zawiodła',
      few: 'Te $n, w których pewność zawiodła',
      one: 'Ta jedna, w której pewność zawiodła',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeChanged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n karty, które zmieniły twoje zdanie',
      many: '$n kart, które zmieniły twoje zdanie',
      few: '$n karty, które zmieniły twoje zdanie',
      one: 'Karta, która zmieniła twoje zdanie',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeBlind(String subject) {
    return '5 nowych kart: $subject';
  }

  @override
  String get storyPracticeNone =>
      'Na razie nie ma czego ćwiczyć: odpowiedz na kilka kart, a się pojawi.';

  @override
  String get storyFirstCard => 'Pierwsza karta';

  @override
  String storyReached(String level) {
    return 'Osiągnięto: $level';
  }

  @override
  String storyBestStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Najlepsza seria: $n dni',
      many: 'Najlepsza seria: $n dni',
      few: 'Najlepsza seria: $n dni',
      one: 'Najlepsza seria: 1 dzień',
    );
    return '$_temp0';
  }

  @override
  String storyCardsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n przeczytanej karty',
      many: '$n przeczytanych kart',
      few: '$n przeczytane karty',
      one: '1 przeczytana karta',
    );
    return '$_temp0';
  }

  @override
  String get storyToday => 'Dziś';

  @override
  String get storySeePath => 'Zobacz ścieżkę';

  @override
  String exploreFreshCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nowej karty na górze',
      many: '$n nowych kart na górze',
      few: '$n nowe karty na górze',
      one: '1 nowa karta na górze',
    );
    return '$_temp0';
  }

  @override
  String get exploreUpToDate => 'Jesteś na bieżąco: na razie nic nowego.';

  @override
  String get deeperTitle => 'Zgłęb temat';

  @override
  String get deeperSimple => 'Wyjaśnij prosto';

  @override
  String get deeperWhy => 'Dlaczego to ważne';

  @override
  String get deeperSides => 'Obie strony';

  @override
  String get deeperExample => 'Przykład z codziennego życia';

  @override
  String get deeperQuiz => 'Sprawdź mnie na nowym przykładzie';

  @override
  String get deeperQuizRight => 'Dobrze.';

  @override
  String get deeperQuizWrong => 'Niezupełnie.';

  @override
  String get mathsDailySolve => 'Rozwiąż';

  @override
  String get mathsDailySolved => 'Rozwiązane';

  @override
  String get mathsDailyMissed => 'Tym razem nie';

  @override
  String get mathsDailyTomorrow => 'Jutro kolejne';

  @override
  String get mathsDailyAnother => 'Jeszcze jedno takie';

  @override
  String goalShelf(String goal) {
    return 'Przyda ci się: $goal';
  }

  @override
  String get goalDecide => 'Codzienne decyzje';

  @override
  String get goalPeople => 'Ludzie';

  @override
  String get goalBusiness => 'Praca i biznes';

  @override
  String get goalMoney => 'Pieniądze i zakupy';

  @override
  String get goalHealth => 'Zdrowie';

  @override
  String get goalDecideLine => 'Wybory, ryzyko i szanse, bez zgadywania.';

  @override
  String get goalNews => 'Wiadomości i social media';

  @override
  String get goalNewsLine => 'Nagłówki, statystyki i posty: co się broni.';

  @override
  String get goalPeopleLine =>
      'Kto chce cię przekonać i jak zostać zrozumianym.';

  @override
  String get goalBusinessLine =>
      'Negocjacje, zachęty i liczby stojące za pomysłem.';

  @override
  String get goalMoneyLine =>
      'Ceny, promocje, odsetki: pułapki w każdej ofercie.';

  @override
  String get goalHealthLine => 'Diety, kuracje i badania: co mówią dowody.';

  @override
  String mathsDailyStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dni z rzędu',
      many: '$n dni z rzędu',
      few: '$n dni z rzędu',
      one: '$n dzień z rzędu',
    );
    return '$_temp0';
  }

  @override
  String get deeperYourTake => 'Twoja myśl pod lupą';

  @override
  String get deeperYourTakeHint => 'Napisz, co o tym myślisz…';

  @override
  String get deeperAnalyse => 'Przeanalizuj';

  @override
  String get deeperAsk => 'Zapytaj o tę kartę';

  @override
  String get deeperAskHint => 'Twoje pytanie…';

  @override
  String get deeperSend => 'Zapytaj';

  @override
  String get deeperSource => 'Źródło';

  @override
  String get deeperOpenSource => 'Otwórz oryginał';

  @override
  String get deeperAiNote => 'Odpowiada AI: może się mylić.';

  @override
  String get deeperBusy => 'Myślę…';

  @override
  String get deeperTomorrow => 'Na dziś wystarczy: jutro więcej.';

  @override
  String get deeperTryAgain => 'Nie dotarło. Spróbuj za chwilę.';

  @override
  String get deeperUnavailable => 'W tej chwili niedostępne. Spróbuj później.';

  @override
  String get deeperPaused => 'Odpowiedzi mają dziś przerwę. Wracają jutro.';

  @override
  String newsOutlets(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n redakcji',
      many: '$n redakcji',
      few: '$n redakcje',
      one: '1 redakcja',
    );
    return '$_temp0';
  }

  @override
  String newsHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n godz. temu',
      zero: 'Przed chwilą',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dnia temu',
      many: '$n dni temu',
      few: '$n dni temu',
      one: 'Wczoraj',
    );
    return '$_temp0';
  }

  @override
  String get newsWorld => 'Świat';

  @override
  String get newsKeyPoints => 'Najważniejsze';

  @override
  String get newsBehind => 'Co stoi za tą wiadomością';

  @override
  String get newsMeansForYou => 'Co to znaczy dla ciebie';

  @override
  String get newsMeans => 'Co to znaczy';

  @override
  String get newsHappenedBefore => 'To już się zdarzyło';

  @override
  String get newsSources => 'Źródła';

  @override
  String get newsMadeFrom =>
      'Napisane przez Astute na podstawie tych artykułów i z nimi sprawdzone.';

  @override
  String get newsWhyItMatters => 'Dlaczego to ważne';

  @override
  String get deeperDeclined => 'Na to nie może odpowiedzieć.';

  @override
  String get deeperPlusOnly => 'Z Astute+';

  @override
  String get deeperSimpleLead =>
      'Idea karty opowiedziana tak, jak ciekawemu dziesięciolatkowi.';

  @override
  String get deeperSidesLead =>
      'Najmocniejsze argumenty obu stron i to, co rozstrzygnęłoby sprawę.';

  @override
  String get deeperExampleLead =>
      'Chwila ze zwykłego dnia, w której ta idea się pojawia.';

  @override
  String get deeperQuizLead =>
      'Przypadek, o którym karta nie mówi: jedno pytanie, trzy odpowiedzi.';

  @override
  String get deeperYourTakeLead =>
      'Co trzyma się w twoim rozumowaniu, gdzie się potyka, i pytanie, które je sprawdzi.';

  @override
  String get deeperAskLead =>
      'Wszystko, czego po tej karcie chcesz się dowiedzieć.';

  @override
  String get deeperSideA => 'Jedna strona';

  @override
  String get deeperSideB => 'Druga strona';

  @override
  String get deeperVersus => 'VS';

  @override
  String get deeperRetry => 'Spróbuj ponownie';

  @override
  String get deeperSimpleGo => 'Wyjaśnij mi to';

  @override
  String get deeperSidesGo => 'Pokaż obie strony';

  @override
  String get deeperExampleGo => 'Daj mi przykład';

  @override
  String get deeperQuizGo => 'Sprawdź mnie';

  @override
  String get bookOfTheWeek => 'Książka tygodnia';

  @override
  String bookIdeas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n idei',
      many: '$n idei',
      few: '$n idee',
      one: '1 idea',
    );
    return '$_temp0';
  }

  @override
  String bookMoreTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jeszcze $n idei z tej książki',
      many: 'Jeszcze $n idei z tej książki',
      few: 'Jeszcze $n idee z tej książki',
      one: 'Jeszcze jedna idea z tej książki',
    );
    return '$_temp0';
  }

  @override
  String get bookMoreLine =>
      'Cała książka z Astute+, a co tydzień nowe książki za darmo.';

  @override
  String get bookMoreGo => 'Przeczytaj całą książkę';

  @override
  String bookMinutes(int n) {
    return '$n min';
  }

  @override
  String get bookStart => 'Zacznij czytać';

  @override
  String get bookContinue => 'Czytaj dalej';

  @override
  String get bookAgain => 'Przeczytaj ponownie';

  @override
  String get bookTheIdeas => 'Idee';

  @override
  String get bookRecommendedBy => 'Polecają';

  @override
  String get bookFreeThisWeek => 'Za darmo w tym tygodniu';

  @override
  String get booksSeeAll => 'Zobacz wszystkie';

  @override
  String get booksLibraryTitle => 'Wszystkie książki';

  @override
  String get bookDoneTitle => 'Książka przeczytana';

  @override
  String bookDoneLine(int ideas, int minutes) {
    return 'Najważniejsze idee: $ideas, w $minutes min.';
  }

  @override
  String bookDoneCount(int count) {
    return 'Przeczytane książki: $count';
  }

  @override
  String get bookDoneNext => 'Następna książka';

  @override
  String get bookDoneGo => 'Otwórz';

  @override
  String bookRetold(String title, String author) {
    return 'Idee z książki $title ($author) opowiedziane słowami Astute. Całą książkę znajdziesz w księgarni.';
  }

  @override
  String get foundersTitle => 'Co czytają założyciele';

  @override
  String founderBookCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n książki',
      many: '$n książek',
      few: '$n książki',
      one: '1 książka',
    );
    return '$_temp0';
  }

  @override
  String get founderTheirBooks => 'Polecane książki';

  @override
  String founderRole(String id, String role) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'bill_gates': 'Współzałożyciel Microsoftu',
      'warren_buffett': 'Inwestor, który zbudował Berkshire Hathaway',
      'mark_zuckerberg': 'Założyciel Facebooka',
      'charlie_munger': 'Wspólnik Warrena Buffetta w Berkshire Hathaway',
      'marc_andreessen': 'Współzałożyciel Netscape i Andreessen Horowitz',
      'tobi_lutke': 'Założyciel Shopify',
      'naval_ravikant': 'Współzałożyciel AngelList',
      'other': '$role',
    });
    return '$_temp0';
  }

  @override
  String founderWhere(String id, String where) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'gates_summer': 'GatesNotes, jego książki na lato',
      'berkshire_meeting':
          'doroczne zgromadzenie akcjonariuszy Berkshire Hathaway',
      'berkshire_letter': 'jego list do akcjonariuszy Berkshire Hathaway',
      'year_of_books': 'A Year of Books, na Facebooku',
      'publisher_praise': 'jego rekomendacja na stronie wydawcy',
      'ferriss_five': 'The Tim Ferriss Show, wśród pięciu najlepszych książek, jakie przeczytał',
      'other': '$where',
    });
    return '$_temp0';
  }

  @override
  String founderAbout(String name) {
    return 'To książki polecone publicznie, w cytowanych słowach, z miejscem, w którym to padło. $name nie ma żadnego związku z Astute.';
  }

  @override
  String founderPhoto(String author, String licence) {
    return 'Zdjęcie: $author, $licence, Wikimedia Commons, przycięte';
  }

  @override
  String founderAlso(String names) {
    return 'Polecają też: $names';
  }

  @override
  String get firstCardTitle => 'Twoja pierwsza karta';

  @override
  String get firstCardSwipeOn => 'Przesuń, by przejść dalej';

  @override
  String get trialOfferTitle => 'Wypróbuj cały Astute+.';

  @override
  String get trialOfferMark => 'Astute+.';

  @override
  String get trialOfferLine =>
      'Dzisiejsze pięć kart czeka na ciebie tak czy inaczej.';

  @override
  String get trialStepToday => 'Dziś';

  @override
  String get trialStepTodayLine => 'Otwiera się cały Astute+. Nic nie płacisz.';

  @override
  String trialStepDay(int day) {
    return 'Dzień $day';
  }

  @override
  String trialStepReminderLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Wysyłamy ci powiadomienie: zostało $days dni.',
      many: 'Wysyłamy ci powiadomienie: zostało $days dni.',
      few: 'Wysyłamy ci powiadomienie: zostały $days dni.',
      one: 'Wysyłamy ci powiadomienie: został 1 dzień.',
    );
    return '$_temp0';
  }

  @override
  String get trialStepChargeLine =>
      'Odnawia się co roku. Anuluj co najmniej 24 godziny wcześniej, a nic nie zapłacisz.';

  @override
  String get trialOfferStart => 'Zacznij okres próbny';

  @override
  String get trialOfferFree => 'Kontynuuj za darmo';

  @override
  String get paywallStepFree => 'Wszystko za darmo';

  @override
  String get paywallStepRemind => 'Przypominamy ci';

  @override
  String get paywallChargedToday => 'Płatność dziś · Anuluj, kiedy chcesz';

  @override
  String paywallGoalTitle(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'Dla tych, którzy chcą lepiej decydować.',
      'money': 'Dla tych, których w sprawach pieniędzy nikt nie nabierze.',
      'people': 'Dla tych, którzy chcą rozumieć ludzi.',
      'news': 'Dla tych, którzy nie łapią się na nagłówki.',
      'health': 'Dla tych, którzy w sprawach zdrowia chcą dowodów.',
      'business': 'Dla tych, którzy w pracy chcą widzieć jasno.',
      'other': 'Dla tych, którzy chcą widzieć jasno.',
    });
    return '$_temp0';
  }

  @override
  String paywallGoalMark(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'decydować.',
      'money': 'pieniędzy',
      'people': 'ludzi.',
      'news': 'nagłówki.',
      'health': 'dowodów.',
      'business': 'jasno.',
      'other': 'jasno.',
    });
    return '$_temp0';
  }

  @override
  String paywallMadeLine(String subjects) {
    return 'Pięć kart dziennie na twoim poziomie, z tematów: $subjects. Te, w których się mylisz, wracają, aż zostaną w głowie. I widzisz, jak się zmieniasz, tydzień po tygodniu.';
  }

  @override
  String subjectsTwo(String a, String b) {
    return '$a i $b';
  }

  @override
  String subjectsThree(String a, String b, String c) {
    return '$a, $b i $c';
  }

  @override
  String get firstWeekTitle => 'Twój pierwszy tydzień';

  @override
  String get firstMonthTitle => 'Twój pierwszy miesiąc';

  @override
  String firstOfferDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dnia czytania',
      many: '$n dni czytania',
      few: '$n dni czytania',
      one: 'Jeden dzień czytania',
    );
    return '$_temp0';
  }

  @override
  String get firstWeekBest => 'Najlepsza karta tygodnia';

  @override
  String get firstMonthBest => 'Najlepsza karta miesiąca';

  @override
  String firstOfferBestWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'said': 'Opowiedziałeś o niej komuś.',
      'liked': 'Spodobała ci się.',
      'saved': 'Zapisałeś ją.',
      'changed': 'Zmieniła twoje zdanie.',
      'right': 'Odpowiedziałeś dobrze.',
      'other': 'Zachowałeś ją.',
    });
    return '$_temp0';
  }

  @override
  String firstOfferTrialTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ za darmo przez $days dnia',
      many: 'Astute+ za darmo przez $days dni',
      few: 'Astute+ za darmo przez $days dni',
      one: 'Astute+ za darmo przez jeden dzień',
    );
    return '$_temp0';
  }

  @override
  String get firstOfferPlusLine =>
      'Codziennie wszystkie pięć kart wybrane dla ciebie, wszystkie kursy i książki w 15 minut.';

  @override
  String get firstOfferNotNow => 'Nie teraz';

  @override
  String get listenEntry => 'Posłuchaj dzisiejszej piątki';

  @override
  String get listenEntryShort => 'Posłuchaj';

  @override
  String get listenTitle => 'Dzisiejsza piątka';

  @override
  String get listenQuestion => 'Pytanie';

  @override
  String get listenThink => 'Pomyśl chwilę…';

  @override
  String get listenAnswer => 'Odpowiedź';

  @override
  String get listenPreparing => 'Przygotowuję głos…';

  @override
  String get listenWaiting => 'Następna karta jest w drodze…';

  @override
  String get listenFreeNote =>
      'Pierwsza karta jest za darmo, pozostałe z Astute+.';

  @override
  String get listenOfferTitle =>
      'Pozostałe dzisiejsze karty, przeczytane dla ciebie';

  @override
  String get listenOfferLine =>
      'Z Astute+ słuchasz wszystkich pięciu każdego dnia, nawet przy zablokowanym ekranie.';

  @override
  String get listenNothing => 'Na tej karcie nie ma nic do posłuchania';

  @override
  String get listenCardUnavailable => 'Teraz niedostępne';

  @override
  String get listenUnavailable =>
      'Słuchanie jest teraz niedostępne. Spróbuj później.';

  @override
  String get listenTomorrow => 'Na dziś to koniec słuchania: jutro więcej.';

  @override
  String get listenDone => 'Wszystkie dzisiejsze karty wysłuchane.';

  @override
  String get listenAgain => 'Posłuchaj jeszcze raz';

  @override
  String get listenNextCard => 'Następna karta';

  @override
  String summaryReadIn(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Przeczytaj w $minutes minuty',
      many: 'Przeczytaj w $minutes minut',
      few: 'Przeczytaj w $minutes minuty',
      one: 'Przeczytaj w 1 minutę',
    );
    return '$_temp0';
  }

  @override
  String get summaryContinue => 'Czytaj dalej';

  @override
  String get summaryAgain => 'Przeczytaj ponownie';

  @override
  String summaryPartOf(int part, int of) {
    return 'Część $part z $of';
  }

  @override
  String summaryMinutesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'zostało $n min',
      many: 'zostało $n min',
      few: 'zostały $n min',
      one: 'została 1 min',
    );
    return '$_temp0';
  }

  @override
  String summaryListenFor(int minutes) {
    return 'Słuchaj · $minutes min';
  }

  @override
  String get summaryPause => 'Pauza';

  @override
  String get summaryResume => 'Słuchaj dalej';

  @override
  String get summaryFreeNote =>
      'Pierwsza część jest za darmo, reszta w Astute+.';

  @override
  String get summaryTitle => 'Streszczenie';

  @override
  String get summaryNowPlaying => 'Teraz odtwarzane';

  @override
  String get summaryNextPart => 'Następna część';

  @override
  String get summaryFinish => 'Zakończ';

  @override
  String get summaryContents => 'Spis treści';

  @override
  String summaryDoneTitle(String title) {
    return 'Przeczytane: $title';
  }

  @override
  String get summaryDoneLine => 'Karty tej książki pomogą zapamiętać jej idee.';

  @override
  String get summaryToCards => 'Idee w kartach';

  @override
  String get summaryBackToBook => 'Wróć do książki';

  @override
  String get summaryGateTitle => 'Reszta streszczenia jest w Astute+';

  @override
  String summaryGateLine(int parts) {
    return 'Wszystkie części ($parts) do czytania i słuchania, w każdej książce. Książki tygodnia są darmowe dla wszystkich.';
  }

  @override
  String get summaryNeedsNetwork => 'To streszczenie raz potrzebuje internetu.';

  @override
  String get bookAudioBack => '15 sekund wstecz';

  @override
  String get bookAudioWaiting => 'Następna część już się ładuje…';

  @override
  String get bookAudioDone => 'Wysłuchane do końca.';

  @override
  String get bookAudioOfferTitle => 'Posłuchaj reszty książki';

  @override
  String get bookAudioOfferLine =>
      'Z Astute+ każde streszczenie przeczytamy ci w całości, nawet przy zablokowanym ekranie.';

  @override
  String get bookAudioStop => 'Zatrzymaj słuchanie';

  @override
  String get bookAudioOpen => 'Otwórz odtwarzacz';

  @override
  String get inviteSection => 'Znajomi';

  @override
  String get inviteRow => 'Zaproś znajomego';

  @override
  String get inviteRowLine => 'Tydzień Astute+ dla was obojga';

  @override
  String get inviteCodeRow => 'Masz kod?';

  @override
  String get inviteCodeAccepted => 'Kod przyjęty';

  @override
  String get inviteCodeAcceptedLine =>
      'Twój tydzień zacznie się, gdy skończysz pierwszy dzień';

  @override
  String get inviteSheetLine =>
      'Wyślij znajomemu swój kod. Gdy skończy pierwszy dzień, pięć kart, każde z was dostanie tydzień Astute+.';

  @override
  String get inviteYourCode => 'Twój kod';

  @override
  String get inviteCopy => 'Kopiuj';

  @override
  String get inviteSend => 'Wyślij zaproszenie';

  @override
  String inviteRules(int cap) {
    return 'Dotyczy nowego konta, które nigdy nie miało Astute+. Ty dostajesz do $cap tygodni w roku.';
  }

  @override
  String inviteWeeksSoFar(int n, int cap) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n z $cap tygodni w tym roku',
    );
    return '$_temp0';
  }

  @override
  String inviteCapped(int cap) {
    return 'Masz już $cap tygodni na ten rok. Twoi znajomi nadal dostaną swój.';
  }

  @override
  String inviteMessage(String code, String link) {
    return 'Zapraszam cię do Astute: pięć kart dziennie, żeby głowa była w formie. Z moim kodem $code, gdy skończysz pierwszy dzień, oboje dostaniemy tydzień Astute+.\n$link';
  }

  @override
  String inviteMessageCapped(String code, String link) {
    return 'Zapraszam cię do Astute: pięć kart dziennie, żeby głowa była w formie. Z moim kodem $code, gdy skończysz pierwszy dzień, dostaniesz tydzień Astute+ w prezencie.\n$link';
  }

  @override
  String get inviteCodeTitle => 'Kod od znajomego';

  @override
  String get inviteCodeLine =>
      'Wpisz kod, który wysłał ci znajomy. Gdy skończysz pierwszy dzień, każde z was dostanie tydzień Astute+.';

  @override
  String get inviteCodeUse => 'Użyj kodu';

  @override
  String get inviteCodeWaitingLine =>
      'Skończ pierwszy dzień, pięć kart: wtedy zacznie się tydzień Astute+, dla ciebie i dla znajomego, który cię zaprosił.';

  @override
  String get inviteRefusedUnknown =>
      'Taki kod nie istnieje. Sprawdź znaki i spróbuj ponownie.';

  @override
  String get inviteRefusedOwn => 'To twój własny kod: wyślij go znajomemu.';

  @override
  String get inviteRefusedUsed => 'Kod od znajomego został już użyty.';

  @override
  String get inviteRefusedLate =>
      'Kody są dla nowych kont, w ich pierwszym tygodniu.';

  @override
  String get inviteRefusedPlus =>
      'Kody są dla kont, które nigdy nie miały Astute+.';

  @override
  String get inviteSuccessTitle => 'Tydzień Astute+ w prezencie.';

  @override
  String get inviteSuccessPlan => 'Astute+ · tydzień';

  @override
  String inviteSuccessUntil(String date) {
    return 'Do $date';
  }

  @override
  String get inviteSuccessFoot =>
      'Nic do zapłacenia i nic do anulowania: potem wracasz do planu darmowego.';

  @override
  String inviteEarned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n znajomych skończyło pierwszy dzień: $n tygodnia Astute+ dla ciebie.',
      many:
          '$n znajomych skończyło pierwszy dzień: $n tygodni Astute+ dla ciebie.',
      few:
          '$n znajomych skończyło pierwszy dzień: $n tygodnie Astute+ dla ciebie.',
      one: 'Znajomy skończył pierwszy dzień: tydzień Astute+ dla ciebie.',
    );
    return '$_temp0';
  }

  @override
  String get firstDayTitle => 'Twój pierwszy dzień za tobą';

  @override
  String firstDayRight(int right, int total) {
    return 'Trafiłeś $right z $total.';
  }

  @override
  String get firstDayRemind => 'Przypomnij mi jutro';

  @override
  String firstDayReminded(String time) {
    return 'Przypomnimy ci jutro o $time.';
  }

  @override
  String firstDaySureEven(int sure, int right, int total) {
    return 'Byłeś pewien na $sure% i trafiłeś $right z $total: prawie po równo.';
  }

  @override
  String firstDaySureUnder(int sure, int right, int total) {
    return 'Byłeś pewien na $sure% i trafiłeś $right z $total: wiesz więcej, niż myślisz.';
  }

  @override
  String firstDaySureOver(int sure, int right, int total) {
    return 'Byłeś pewien na $sure% i trafiłeś $right z $total. Za kilka dni zobaczysz, ile warte jest twoje „na pewno”.';
  }

  @override
  String get firstDayOpensTomorrow => 'jutro';

  @override
  String get firstDaySeeYou => 'Do jutra';

  @override
  String get earlyReadingTag => 'Pierwszy odczyt';

  @override
  String earlyReadingAll(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n razy powiedziałeś $level% i za każdym razem miałeś rację',
      many: '$n razy powiedziałeś $level% i za każdym razem miałeś rację',
      few: '$n razy powiedziałeś $level% i za każdym razem miałeś rację',
      two: 'dwa razy powiedziałeś $level% i za każdym razem miałeś rację',
      one: 'raz powiedziałeś $level% i miałeś rację',
    );
    return 'Na razie: $_temp0.';
  }

  @override
  String earlyReadingNone(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n razy powiedziałeś $level% i za każdym razem się pomyliłeś',
      many: '$n razy powiedziałeś $level% i za każdym razem się pomyliłeś',
      few: '$n razy powiedziałeś $level% i za każdym razem się pomyliłeś',
      two: 'dwa razy powiedziałeś $level% i za każdym razem się pomyliłeś',
      one: 'raz powiedziałeś $level% i się pomyliłeś',
    );
    return 'Na razie: $_temp0.';
  }

  @override
  String earlyReadingSome(int level, int n, int right) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n razy',
      many: '$n razy',
      few: '$n razy',
      two: 'dwa razy',
    );
    String _temp1 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right razy',
      many: '$right razy',
      few: '$right razy',
      two: 'dwa razy',
      one: 'raz',
    );
    return 'Na razie: $_temp0 powiedziałeś $level% i $_temp1 miałeś rację.';
  }

  @override
  String get journeyClearEyebrow => 'W tym tygodniu odsłonięte';

  @override
  String journeyClearBlind(String subject) {
    return 'Twój martwy punkt: $subject';
  }

  @override
  String journeyClearStrong(String subject) {
    return 'Twoja mocna strona: $subject';
  }

  @override
  String journeyClearShare(String pct, int n) {
    return '$pct dobrze w twoich ostatnich $n odpowiedziach na ten temat.';
  }

  @override
  String journeyClearMemoryDays(int days, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dniach',
      many: '$days dniach',
      few: '$days dniach',
      two: 'dwóch dniach',
      one: 'jednym dniu',
    );
    return 'Po $_temp0 wciąż pamiętasz $right z $of.';
  }

  @override
  String journeyClearMemoryWeeks(int weeks, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks tygodniach',
      many: '$weeks tygodniach',
      few: '$weeks tygodniach',
      one: 'tygodniu',
    );
    return 'Po $_temp0 wciąż pamiętasz $right z $of.';
  }

  @override
  String get journeyClearBlindNotYet =>
      'Sześć odpowiedzi w dwóch tematach, a tu pojawi się ten, w którym mylisz się najczęściej.';

  @override
  String get journeyClearStrongNotYet =>
      'Sześć odpowiedzi w jednym temacie, a tu pojawi się ten, w którym jesteś najmocniejszy.';

  @override
  String journeyClearSureNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Jeszcze $n odpowiedzi z pewnością, a tu pojawi się pierwszy odczyt.',
      many:
          'Jeszcze $n odpowiedzi z pewnością, a tu pojawi się pierwszy odczyt.',
      few:
          'Jeszcze $n odpowiedzi z pewnością, a tu pojawi się pierwszy odczyt.',
      one: 'Jeszcze jedna odpowiedź z pewnością, a tu pojawi się pierwszy odczyt.',
    );
    return '$_temp0';
  }

  @override
  String get journeyClearMemoryNotYet =>
      'Karty wracają po 2, 7 i 21 dniach: tu zobaczysz, ile wciąż pamiętasz.';

  @override
  String get journeyPreviewDoor =>
      'Co tydzień inna liczba. Resztę otwiera Astute+.';

  @override
  String weekSheetOf(String date) {
    return 'Tydzień od $date';
  }

  @override
  String weekSheetRightValue(int right, int n) {
    return '$right z $n';
  }

  @override
  String get weekSheetRightLabel => 'Dobre odpowiedzi';

  @override
  String weekSheetAcross(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'z $n odpowiedzi',
      many: 'z $n odpowiedzi',
      few: 'z $n odpowiedzi',
      one: 'z 1 odpowiedzi',
    );
    return '$_temp0';
  }

  @override
  String get weekSheetOverLabel => 'Gdzie ufasz sobie za bardzo';

  @override
  String get weekSheetMemoryLabel => 'Co wciąż pamiętasz';

  @override
  String get weekSheetAccount => 'Zachowaj swój tydzień na każdym telefonie';

  @override
  String giftTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ jest twój przez $days dni.',
      many: 'Astute+ jest twój przez $days dni.',
      few: 'Astute+ jest twój przez $days dni.',
      one: 'Astute+ jest twój przez jeden dzień.',
    );
    return '$_temp0';
  }

  @override
  String get giftMark => 'twój';

  @override
  String get giftLine => 'Bez karty płatniczej, nic do anulowania.';

  @override
  String get giftStepEndLine =>
      'Wracasz do planu darmowego. Nic nie pobieramy.';

  @override
  String get giftStart => 'Zacznij czytać';

  @override
  String giftEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ jest twój jeszcze przez $days dni.',
      many: 'Astute+ jest twój jeszcze przez $days dni.',
      few: 'Astute+ jest twój jeszcze przez $days dni.',
      one: 'Ostatni dzień Astute+.',
    );
    return '$_temp0';
  }

  @override
  String giftPlanUntil(String date) {
    return 'Astute+ · w prezencie do $date';
  }

  @override
  String get giftEndEyebrow => 'Twój prezent się skończył';

  @override
  String giftEndTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Twoje $days dni z Astute+.',
      many: 'Twoje $days dni z Astute+.',
      few: 'Twoje $days dni z Astute+.',
      one: 'Twój dzień z Astute+.',
    );
    return '$_temp0';
  }

  @override
  String get giftEndDaysLabel => 'dni czytania';

  @override
  String giftEndBackRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'najpierw błąd, potem dobrze',
      many: 'najpierw błąd, potem dobrze',
      few: 'najpierw błąd, potem dobrze',
      one: 'najpierw błąd, potem dobrze',
    );
    return '$_temp0';
  }

  @override
  String get giftLossTitle => 'Od dziś, w planie darmowym';

  @override
  String giftLossRandom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n z twoich pięciu kart jest losowych.',
      many: '$n z twoich pięciu kart jest losowych.',
      few: '$n z twoich pięciu kart są losowe.',
      one: 'Jedna z twoich pięciu kart jest losowa.',
    );
    return '$_temp0';
  }

  @override
  String get giftLossMisses =>
      'Te, w których się mylisz, nie wracają już w twojej piątce: czekają w zakładce Odkrywaj.';

  @override
  String get giftLossAsk => 'Asystent przy każdej karcie zostaje w Astute+.';

  @override
  String get giftKeep => 'Zostań przy Astute+';

  @override
  String sixthRandomToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Dziś $n z twojej piątki było losowych.',
      many: 'Dziś $n z twojej piątki było losowych.',
      few: 'Dziś $n z twojej piątki były losowe.',
      one: 'Dziś jedna z twojej piątki była losowa.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTodayPlus =>
      'Z Astute+ cała piątka byłaby wybrana dla ciebie.';

  @override
  String sixthRandomTomorrow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jutro $n z twojej piątki będzie losowych.',
      many: 'Jutro $n z twojej piątki będzie losowych.',
      few: 'Jutro $n z twojej piątki będą losowe.',
      one: 'Jutro jedna z twojej piątki będzie losowa.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTomorrowPlus =>
      'Z Astute+ cała piątka wybrana dla ciebie: z twojego miksu, na twoim poziomie.';

  @override
  String sixthSureWrong(String sure) {
    return 'Dziś pomyliłeś się w karcie, której byłeś pewien na $sure.';
  }

  @override
  String get sixthSureWrongPlus => 'Z Astute+ wraca w twojej piątce.';

  @override
  String sixthMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Wróciło $n kart, w których się pomyliłeś: czekają w zakładce Odkrywaj.',
      many:
          'Wróciło $n kart, w których się pomyliłeś: czekają w zakładce Odkrywaj.',
      few:
          'Wróciły $n karty, w których się pomyliłeś: czekają w zakładce Odkrywaj.',
      one: 'Wróciła karta, w której się pomyliłeś: czeka w zakładce Odkrywaj.',
    );
    return '$_temp0';
  }

  @override
  String get sixthMissesPlus =>
      'Z Astute+ twoje błędy wracają w piątce, jeden dziennie.';

  @override
  String sixthLevel(String subject, int right, int of) {
    return '$subject: masz dobrze $right z $of.';
  }

  @override
  String sixthLevelPlus(String subject) {
    return 'Z Astute+ karty z tematu $subject byłyby o poziom wyżej.';
  }

  @override
  String get paywallScience =>
      'Kalibrację da się zmierzyć i wyćwiczyć dzięki informacji zwrotnej. Astute mierzy twoją.';

  @override
  String get paywallScienceSource =>
      'Badania nad prognozowaniem: Tetlock, Mellers';

  @override
  String get paywallWarnBefore => 'Uprzedzimy cię dwa dni przed obciążeniem';

  @override
  String get plusInTheAppAndroid =>
      'Astute+ jest w aplikacji: pobierz Astute na Androida, aby zacząć darmowy okres próbny. Na iPhone’a już wkrótce.';

  @override
  String get exploreCapTitle => 'Na dziś to koniec zakładki Odkrywaj.';

  @override
  String exploreCapLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Przeczytałeś $n kart poza swoją piątką. Jutro będą kolejne.',
      many: 'Przeczytałeś $n kart poza swoją piątką. Jutro będą kolejne.',
      few: 'Przeczytałeś $n karty poza swoją piątką. Jutro będą kolejne.',
      one: 'Przeczytałeś jedną kartę poza swoją piątką. Jutro będą kolejne.',
    );
    return '$_temp0';
  }

  @override
  String get exploreCapPlus => 'Z Astute+ zakładka Odkrywaj nie ma końca.';

  @override
  String todayLineSure(int right, int asked, int sure) {
    return 'Wczoraj $right z $asked, przy pewności $sure%.';
  }

  @override
  String todayLineRight(int right, int asked) {
    return 'Wczoraj $right z $asked.';
  }

  @override
  String get todayLineRead => 'Wczoraj przeczytałeś wszystkie pięć.';

  @override
  String todayLineFirstSubject(String subject) {
    return 'Dziś pierwsza karta z działu: $subject.';
  }

  @override
  String freezeSavedLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Nie było cię $days dni: twoja seria jest bezpieczna.',
      many: 'Nie było cię $days dni: twoja seria jest bezpieczna.',
      few: 'Nie było cię $days dni: twoja seria jest bezpieczna.',
      one: 'Wczoraj cię nie było: twoja seria jest bezpieczna.',
    );
    return '$_temp0';
  }

  @override
  String freezeCoversLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Opuść dzień, a seria przetrwa: masz $n zamrożeń.',
      many: 'Opuść dzień, a seria przetrwa: masz $n zamrożeń.',
      few: 'Opuść dzień, a seria przetrwa: masz $n zamrożenia.',
      one: 'Opuść dzień, a seria przetrwa: masz 1 zamrożenie.',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentEyebrow => 'Z rzędu';

  @override
  String streakMomentUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dni',
      many: 'dni',
      few: 'dni',
      one: 'dzień',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentWeek =>
      'Cały tydzień. Jutro jedna karta więcej z pięciu będzie wybrana dla ciebie.';

  @override
  String streakMomentNext(int next) {
    return 'Jutro będzie $next.';
  }

  @override
  String get deeperWatchMore => 'Obejrzyj wideo';

  @override
  String get introTopicsTitle => 'Dwadzieścia tematów';

  @override
  String get introMixTitle => 'Ty wybierasz miks';

  @override
  String get introMixLine =>
      'Ścisz temat, żeby widzieć go mniej, albo wyłącz na dobre.';

  @override
  String get introThirtyTitle => 'Dwie minuty dziennie';

  @override
  String get introThirtyLine =>
      'Jedno powiadomienie, pięć kart i seria, której nie będziesz chciał przerwać.';

  @override
  String introNotifyWhen(String time) {
    return 'Jutro, $time';
  }

  @override
  String get introNotifyLine => 'Twoja piątka jest gotowa.';

  @override
  String get introOneOfFive => '1 Z 5';

  @override
  String get introDayOne => 'DZIEŃ 2';

  @override
  String get introTapTomorrow => 'DOTKNIJ JUTRO, BY SIĘ DOWIEDZIEĆ';

  @override
  String get introDayOneTomorrow => 'DZIEŃ 1 · DZIŚ';

  @override
  String get introDaySevenStreak => 'DZIEŃ 7 · PIERWSZA SERIA';

  @override
  String get introRainLine =>
      'Co rano pięć nowych, wybranych ze wszystkich dwudziestu.';

  @override
  String get gameStepSixty1 => 'Osiem twierdzeń, jedna minuta';

  @override
  String get gameStepSixty2 => 'Szybko: Prawda czy Fałsz';

  @override
  String get gameStepSixty3 => 'Podtrzymaj serię';

  @override
  String get gameStepBigger1 => 'Dwie karty, dwie liczby';

  @override
  String get gameStepBigger2 => 'Stuknij większą';

  @override
  String get gameStepBigger3 => 'Poznaj prawdziwe liczby';

  @override
  String get gameStepRange1 => 'Zgadnij liczbę';

  @override
  String get gameStepRange2 => 'Wybierz szerokość przedziału';

  @override
  String get gameStepRange3 => 'Wąsko i trafnie daje najwięcej';

  @override
  String get gameStepOrder1 => 'Cztery chwile z historii';

  @override
  String get gameStepOrder2 => 'Ułóż je po kolei';

  @override
  String get gameStepOrder3 => 'Zobacz, które to lata';

  @override
  String get gameVerdictTop => 'Bezbłędnie!';

  @override
  String get gameVerdictGood => 'Świetnie!';

  @override
  String get gameVerdictOk => 'Dobra robota';

  @override
  String get gameVerdictLow => 'Tak trzymaj';

  @override
  String get gameNoBest => 'Twoja pierwsza runda';

  @override
  String get personalWhyTitle => 'Dlaczego chcesz się uczyć?';

  @override
  String get personalWhyLine => 'Wybierz to, co najlepiej do ciebie pasuje.';

  @override
  String get personalWhyWork => 'Do pracy';

  @override
  String get personalWhyWorkLine => 'Bystrzejszy w tym, co robię';

  @override
  String get personalWhyCuriosity => 'Z ciekawości';

  @override
  String get personalWhyCuriosityLine => 'Lubię wiedzieć, jak działa świat';

  @override
  String get personalWhyImpress => 'Żeby zaimponować';

  @override
  String get personalWhyImpressLine =>
      'Coś ciekawego do powiedzenia przy kolacji';

  @override
  String get personalTimeTitle => 'Ile czasu dziennie?';

  @override
  String get personalTimeLine => 'Mało, a regularnie, bije dużo, a rzadko.';

  @override
  String personalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get personalTime2Line => 'Tyle co kawa';

  @override
  String get personalTime5Line => 'Pięć kart, bez pośpiechu';

  @override
  String get personalTime10Line => 'Pięć kart i to, co za nimi stoi';

  @override
  String get personalWhenTitle => 'Kiedy zwykle czytasz?';

  @override
  String get personalWhenLine =>
      'Wtedy ci przypomnimy. Możesz to zmienić w każdej chwili.';

  @override
  String get personalWhenMorning => 'Rano';

  @override
  String get personalWhenLunch => 'W przerwie';

  @override
  String get personalWhenEvening => 'Wieczorem';

  @override
  String get personalGoalTitle => 'Wyznacz cel';

  @override
  String personalGoalLine(int minutes) {
    return '$minutes minut dziennie. Ile dni z rzędu?';
  }

  @override
  String get personalGoalUnit => 'dni z rzędu';

  @override
  String get personalGoalPopular => 'Polecane';

  @override
  String personalGoalCommit(int days) {
    return 'Zrobię $days dni';
  }

  @override
  String get personalGoalMeaning3 => 'Pierwszy smak';

  @override
  String get personalGoalMeaning3Line =>
      'Wystarczy, by sprawdzić, czy to dla ciebie.';

  @override
  String get personalGoalMeaning7 => 'Cały tydzień';

  @override
  String get personalGoalMeaning7Line => 'Siedem dni, trzydzieści pięć kart.';

  @override
  String get personalGoalMeaning14 => 'Całe dwa tygodnie';

  @override
  String get personalGoalMeaning14Line =>
      'Czternaście dni, siedemdziesiąt kart.';

  @override
  String get personalGoalMeaning30 => 'Cały miesiąc';

  @override
  String get personalGoalMeaning30Line =>
      'Trzydzieści dni, sto pięćdziesiąt kart.';

  @override
  String personalGoalCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nowej rzeczy, które poznasz',
      many: '$count nowych rzeczy, które poznasz',
      few: '$count nowe rzeczy, które poznasz',
      one: '1 nowa rzecz, którą poznasz',
    );
    return '$_temp0';
  }

  @override
  String get paywallWhyWorkTitle => 'W pracy\nnikt cię nie nabierze.';

  @override
  String get paywallWhyWorkMark => 'nabierze.';

  @override
  String get paywallWhyCuriousTitle => 'Ciekawość tak,\nnaiwność nie.';

  @override
  String get paywallWhyCuriousMark => 'Ciekawość tak,';

  @override
  String get paywallWhyImpressTitle => 'Najlepsza historia.\nI to prawdziwa.';

  @override
  String get paywallWhyImpressMark => 'prawdziwa.';

  @override
  String streakGoalKept(int goal) {
    return '$goal z rzędu: cel osiągnięty.';
  }

  @override
  String streakGoalToGo(int goal, int left) {
    return 'Twój cel: $goal z rzędu. Zostało $left.';
  }

  @override
  String get moreLikeThis => 'Więcej takich';

  @override
  String moreOfSubject(String subject) {
    return 'Więcej: $subject';
  }

  @override
  String lessOfSubject(String subject) {
    return 'Mniej: $subject';
  }

  @override
  String get notifPreTitle => 'Twoja piątka, punktualnie';

  @override
  String get notifPreLine =>
      'Jedno powiadomienie dziennie z pytaniem, które na ciebie czeka. Godzinę zmienisz w Profilu.';

  @override
  String get notifPreYes => 'Włącz';

  @override
  String get notifPreNotNow => 'Nie teraz';

  @override
  String placePillNear(String place) {
    return 'Blisko: $place';
  }

  @override
  String placePillIn(String place) {
    return 'Region: $place';
  }

  @override
  String get newsAllOfToday => 'Wszystko z dziś';

  @override
  String get newsTodaysNews => 'Dzisiejsze wiadomości';

  @override
  String get newsOverview => 'Przegląd';

  @override
  String get newsExplainSimply => 'Wyjaśnione prosto';

  @override
  String get newsTwoSides => 'Dwie strony';

  @override
  String get newsHowWeGotHere => 'Jak do tego doszło';

  @override
  String get newsListen => 'Słuchaj';

  @override
  String get newsListenAll => 'Słuchaj wszystkiego';

  @override
  String newsMinutes(int n) {
    return '$n min';
  }

  @override
  String newsDeskToday(String desk) {
    return '$desk dziś';
  }

  @override
  String newsStories(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n wiadomości',
      many: '$n wiadomości',
      few: '$n wiadomości',
      one: '1 wiadomość',
    );
    return '$_temp0';
  }

  @override
  String get newsSeeAll => 'Zobacz wszystko';

  @override
  String get newsLead => 'Czołówka';

  @override
  String get newsMoreLikeThis => 'Więcej takich wiadomości?';

  @override
  String get newsSourcesChecked => 'Każdy fakt z nimi sprawdzony';

  @override
  String get profileTipTitle => 'Dopasuj do siebie';

  @override
  String get profileTipLine =>
      'W Profilu możesz zmienić tematy, wybrać umiejętności, które chcesz rozwijać, i przesunąć przypomnienie.';

  @override
  String get profileTipOpen => 'Otwórz Profil';

  @override
  String get profileTipLater => 'Później';

  @override
  String get profileTipEyebrow => 'W profilu';

  @override
  String get notifPreNow => 'teraz';

  @override
  String get profileTipShort =>
      'Wszystko to zmienisz w każdej chwili w Profilu.';

  @override
  String get profileTipSubjects => 'Tematy';

  @override
  String get profileTipSkills => 'Umiejętności';

  @override
  String get profileTipReminder => 'Przypomnienie';

  @override
  String get profileGuideTitle => 'Tutaj dopasujesz Astute do siebie';

  @override
  String get profileGuideLine =>
      'Tematy i umiejętności poniżej. Przypomnienie pod kółkiem zębatym.';

  @override
  String get profileGuideClose => 'Zamknij';

  @override
  String get learnTitle => 'Ucz się';

  @override
  String get learnLine =>
      'Od dziesięciu minut do godziny: wybierz według swojego czasu.';

  @override
  String get learnMiniTitle => 'Kursy';

  @override
  String get learnMiniLine =>
      'Jeden temat w dziesięciu kartach, od łatwych do trudnych.';

  @override
  String get learnMiniDuration => '10 kart · ~10 min';

  @override
  String learnLevel(int n) {
    return 'Poziom $n';
  }

  @override
  String get learnCoursesTitle => 'Kursy';

  @override
  String get learnCoursesLine =>
      'Długie lekcje do czytania, słuchania i oglądania.';

  @override
  String learnCourseDuration(int n, int minutes) {
    return 'Lekcje: $n · $minutes min';
  }

  @override
  String get learnBooksTitle => 'Książki';

  @override
  String get learnBooksLine => 'Cała książka w około 15 minut.';

  @override
  String get learnBookDuration => '~15 min · czytaj lub słuchaj';

  @override
  String get learnContinueCourse => 'Kontynuuj w kursie';

  @override
  String get learnSeeAll => 'Zobacz wszystko';

  @override
  String get learnMiniKicker => 'Kurs';

  @override
  String get learnCourseKicker => 'Kurs na ten temat';

  @override
  String coverMiniLabel(int n) {
    return 'Kurs · $n kart';
  }

  @override
  String get coverCourseLabel => 'Kurs';

  @override
  String signingInWithMethod(String method) {
    return 'Logowanie przez $method…';
  }

  @override
  String get signInVeilDone => 'Gotowe, jesteś zalogowany';

  @override
  String get signInVeilLine => 'Twoje dni są bezpieczne';

  @override
  String get tfWhy => 'Dlaczego';

  @override
  String get tfRightShort => 'Dobrze.';

  @override
  String tfWrongShort(String side) {
    return 'To $side.';
  }

  @override
  String get fiveIntroHead => 'Pięć pytań. Pięć tematów. Jeden wynik.';

  @override
  String get fiveIntroLine =>
      'Dziś te same pięć dla wszystkich. Odpowiedz, zatwierdź i zobacz, jak ci poszło na tle innych.';

  @override
  String get fiveIntroMinutes => 'Około 2 min';

  @override
  String fiveIntroPoints(int max) {
    return '$max pkt';
  }

  @override
  String fiveIntroPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Na razie $n graczy',
      many: 'Na razie $n graczy',
      few: 'Na razie $n graczy',
      one: 'Na razie 1 gracz',
    );
    return '$_temp0';
  }

  @override
  String fiveIntroStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dni z rzędu',
      one: '1 dzień z rzędu',
    );
    return '$_temp0';
  }

  @override
  String get fiveStart => 'Graj';

  @override
  String fiveResume(int n, int total) {
    return 'Dalej · $n z $total';
  }

  @override
  String fiveVerdict(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      '0': 'Trudna piątka dziś.',
      '1': 'Jedna dobrze. Jutro kolejne pięć.',
      '2': 'Dwie dobrze. Nieźle.',
      '3': 'Trzy dobrze. Solidnie.',
      '4': 'Cztery dobrze. Bystro.',
      '5': 'Wszystkie pięć. Bezbłędnie.',
      'other': '$right dobrze.',
    });
    return '$_temp0';
  }

  @override
  String get fiveReview => 'Przejrzyj';

  @override
  String get fiveScore => 'Wynik';

  @override
  String paywallFreeFirst(int n) {
    return 'Pierwsze $n';
  }

  @override
  String get xwTitle => 'Krzyżówka dnia';

  @override
  String get xwTile => 'Krzyżówka';

  @override
  String get xwSkill => 'Pamięć';

  @override
  String get xwAsks => 'Dzisiejsze wiadomości w małej kratce.';

  @override
  String get xwRules =>
      'Mała krzyżówka układana każdego ranka z wiadomości dnia: każda odpowiedź to słowo z jednej z historii, każda podpowiedź to zdanie z samej historii. Mierzy, ile z tego, co czytasz, zostaje w pamięci.';

  @override
  String get xwHow =>
      'Odpowiedzi mają od czterech do ośmiu liter, bez spacji i znaków diakrytycznych.';

  @override
  String get xwMadeFrom => 'Ułożona z';

  @override
  String get xwEvergreen =>
      'Dziś wiadomości jest mało, więc kratka składa się z rzeczy, które pozostają prawdziwe.';

  @override
  String xwWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count słowa',
      many: '$count słów',
      few: '$count słowa',
      one: '1 słowo',
    );
    return '$_temp0';
  }

  @override
  String xwStoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count historii',
      many: '$count historii',
      few: '$count historie',
      one: '1 historia',
    );
    return '$_temp0';
  }

  @override
  String get xwAcross => 'Poziomo';

  @override
  String get xwDown => 'Pionowo';

  @override
  String xwClueHead(int number, String direction) {
    return '$number $direction';
  }

  @override
  String get xwClues => 'Podpowiedzi';

  @override
  String get xwReveal => 'Odkryj';

  @override
  String get xwRevealHint => 'Odkryj literę, słowo lub całą krzyżówkę';

  @override
  String get xwDelete => 'Usuń';

  @override
  String get xwPrev => 'Poprzednia podpowiedź';

  @override
  String get xwNext => 'Następna podpowiedź';

  @override
  String get xwCheck => 'Sprawdź';

  @override
  String get xwCheckHint => 'Sprawdź literę, słowo lub całą krzyżówkę';

  @override
  String get xwCheckLine =>
      'Błędne litery zostaną zaznaczone. Odpowiedzi pozostaną ukryte.';

  @override
  String get xwRevealLine => 'Każda odkryta litera jest liczona.';

  @override
  String get xwThisLetter => 'Ta litera';

  @override
  String get xwThisWord => 'To słowo';

  @override
  String get xwWholeGrid => 'Cała krzyżówka';

  @override
  String xwOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prawie: błędne litery: $count.',
      one: 'Prawie: 1 litera jest błędna.',
    );
    return '$_temp0';
  }

  @override
  String xwCheckOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Błędne litery: $count.',
      one: '1 litera jest błędna.',
    );
    return '$_temp0';
  }

  @override
  String get xwCheckFine => 'Na razie wszystko dobrze.';

  @override
  String get xwCheckEmpty => 'Na razie nie ma czego sprawdzać.';

  @override
  String xwChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wskazane błędne litery: $count.',
      one: 'Wskazano 1 błędną literę.',
    );
    return '$_temp0';
  }

  @override
  String get xwMarked => 'zaznaczona jako błędna';

  @override
  String xwSolved(String time) {
    return 'Rozwiązana w $time';
  }

  @override
  String get xwClean => 'Każde pole samodzielnie.';

  @override
  String get xwFromNews => 'Każde słowo było w dzisiejszych wiadomościach.';

  @override
  String xwHelped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rozwiązana, z odkrytymi literami: $count.',
      one: 'Rozwiązana, z 1 odkrytą literą.',
    );
    return '$_temp0';
  }

  @override
  String get xwTime => 'Czas';

  @override
  String get xwShown => 'Odkryte litery';

  @override
  String get xwWords => 'Słowa';

  @override
  String get xwStories => 'Historie w krzyżówce';

  @override
  String xwSquare(int row, int column, String letter) {
    return 'Wiersz $row, kolumna $column, $letter';
  }

  @override
  String get xwEmpty => 'puste';

  @override
  String get newsWeek => 'Ten tydzień';

  @override
  String get newsWeekTitle => 'Tydzień w wiadomościach';

  @override
  String newsWeekInMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Twój tydzień w $n minut',
      few: 'Twój tydzień w $n minuty',
      one: 'Twój tydzień w minutę',
    );
    return '$_temp0';
  }

  @override
  String newsWeekCount(int stories, int themes) {
    String _temp0 = intl.Intl.pluralLogic(
      stories,
      locale: localeName,
      other: '$stories wiadomości',
      few: '$stories wiadomości',
      one: '1 wiadomość',
    );
    String _temp1 = intl.Intl.pluralLogic(
      themes,
      locale: localeName,
      other: '$themes tematach',
      one: '1 temacie',
    );
    return '$_temp0 w $_temp1';
  }

  @override
  String newsWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Na razie $n dni wiadomości',
      one: 'Na razie 1 dzień wiadomości',
    );
    return '$_temp0';
  }

  @override
  String get newsWeekListen => 'Posłuchaj podsumowania';

  @override
  String get newsWeekIntro => 'Twój tydzień w wiadomościach.';

  @override
  String get newsWeekOutro =>
      'To był Twój tydzień. Każda wiadomość czeka w aplikacji, gdy zechcesz wiedzieć więcej.';

  @override
  String get newsWeekEmptyTitle => 'Twój tydzień wciąż się pisze';

  @override
  String get newsWeekEmptyBody =>
      'Każde poranne wydanie go uzupełnia. Wróć za dzień lub dwa po cały tydzień w kilka minut.';

  @override
  String get newsWeekTop => 'Najważniejsze wiadomości';

  @override
  String get newsWeekOpen => 'Czytaj podsumowanie';

  @override
  String storyCardKind(int n) {
    return 'Historia · $n kadrów';
  }

  @override
  String get storyCardPlay => 'Dotknij, by obejrzeć';

  @override
  String get todayCoverFull => 'Pełny ekran';

  @override
  String get todayCoverStory => 'Historia';

  @override
  String get todayCoverStart => 'Zacznij';

  @override
  String get todayCoverPlay => 'Odtwórz';

  @override
  String get todayCoverHint => 'Otwiera się na pełnym ekranie';

  @override
  String get todayFullContinue => 'Dalej';

  @override
  String get playerPlaying => 'ODTWARZANIE';

  @override
  String get playerPreparing => 'PRZYGOTOWYWANIE';

  @override
  String get playerPaused => 'WSTRZYMANO';

  @override
  String get playerContinueListening => 'SŁUCHAJ DALEJ';

  @override
  String get playerPlayingFromQueue => 'Z TWOJEJ KOLEJKI';

  @override
  String get playerPlayingFromCourse => 'Z KURSU';

  @override
  String get playerSpeed => 'Tempo';

  @override
  String get playerSleep => 'Uśpienie';

  @override
  String get sharpenCheckEyebrow => 'Zastosuj';

  @override
  String get sharpenCheckRight => 'Dobrze';

  @override
  String get sharpenCheckNotQuite => 'Nie całkiem';

  @override
  String get sharpenExerciseEyebrow => 'W tym tygodniu';

  @override
  String get sharpenExerciseTake => 'Zrobię to';

  @override
  String get sharpenExerciseTaken => 'Na twojej liście na ten tydzień';

  @override
  String get sharpenExerciseDone => 'Oznacz jako zrobione';

  @override
  String get sharpenExerciseDoneSaid => 'Zrobione. Dobra robota.';

  @override
  String get sharpenTakeawayTitle => 'Co zabierasz';

  @override
  String get sharpenTakeawayLine =>
      'Wybierz zdanie lub napisz własne. Zostanie w twoim profilu.';

  @override
  String get sharpenTakeawayHint => 'Własnymi słowami';

  @override
  String get sharpenTakeawayKeep => 'Zachowaj';

  @override
  String get sharpenTakeawayKept => 'Zapisano w profilu';

  @override
  String sharpenReviewEyebrow(String title) {
    return 'Powrót do $title';
  }

  @override
  String get sharpenTakeawaysProfile => 'Co zabrałeś';

  @override
  String paywallTrustLine(String date) {
    return 'Anuluj przed $date i nic nie płacisz';
  }

  @override
  String get paywallRemindNote =>
      'Przypomnimy ci 2 dni przed końcem okresu próbnego';

  @override
  String get paywallGetTitle => 'Co dostajesz';

  @override
  String get paywallFaqTitle => 'Pytania';

  @override
  String get paywallFaqIncludeQ => 'Co obejmuje Astute+?';

  @override
  String get paywallFaqIncludeA =>
      'Wszystkie pięć kart wybranych dla ciebie. Asystent AI, który wyjaśnia je po polsku. Wszystkie kursy. Książki, każda w 15 minut, do czytania lub słuchania. Co tydzień notatka o tym, gdzie się mylisz. Karty są na razie po angielsku.';

  @override
  String get paywallFaqRefundQ => 'Czy mogę dostać zwrot?';

  @override
  String get paywallFaqRefundA =>
      'Na iPhonie decyduje Apple: poproś tam. Na Androidzie poproś Google albo napisz do nas.';

  @override
  String get paywallFaqForgetQ => 'A jeśli zapomnę anulować?';

  @override
  String get paywallFaqForgetA =>
      'Jeśli telefon pozwala Astute wysyłać powiadomienia, przypomnimy ci dwa dni przed końcem darmowego okresu próbnego. Jeśli mimo to zostaniesz obciążony, możesz poprosić Apple lub Google o zwrot.';

  @override
  String get paywallFaqCancelQ => 'Jak anulować?';

  @override
  String get paywallFaqCancelA =>
      'W dowolnej chwili w subskrypcjach swojego sklepu: na iPhonie w Ustawieniach, pod swoim imieniem, potem Subskrypcje; na Androidzie w Sklepie Play, w Płatnościach i subskrypcjach. Albo w aplikacji: Profil → Ustawienia → Zarządzaj subskrypcją.';

  @override
  String get paywallFaqBeginnerQ => 'Czy to dla początkujących?';

  @override
  String get paywallFaqBeginnerA =>
      'Tak. Karty zaczynają się na twoim poziomie i podążają za twoimi odpowiedziami, a każda karta sama się tłumaczy. Nie potrzeba żadnych podstaw.';

  @override
  String get paywallFaqMissQ => 'A jeśli opuszczę dzień?';

  @override
  String get paywallFaqMissA =>
      'Nic nie przepada. Przeczytane dni zostają do ponownego otwarcia, a jutrzejsze karty czekają. Nie ma czego nadrabiać.';

  @override
  String get paywallReviewsTitle => 'Co mówią czytelnicy';

  @override
  String get paywallReviewSource => 'Google Play';

  @override
  String paywallReviewTranslated(String language) {
    return 'Przetłumaczono z: $language';
  }

  @override
  String get paywallLangItalian => 'włoskiego';

  @override
  String get paywallTlToday => 'Dziś';

  @override
  String get paywallTlTodayLine => 'Pełny dostęp: każda karta, kurs i książka';

  @override
  String get paywallTlRemindLine => 'Przypominamy ci';

  @override
  String get paywallTlAlmostLine => 'Okres próbny zaraz się kończy';

  @override
  String get paywallTlStartLine =>
      'Zaczyna się plan, chyba że anulujesz co najmniej 24 godziny wcześniej';

  @override
  String paywallHeroTitle(String month) {
    return 'Bystrzejszy do $month';
  }

  @override
  String paywallHeroPlan(String subjects) {
    return 'Twój plan: $subjects · 5 kart dziennie';
  }

  @override
  String get paywallHeroPlanPlain =>
      'Twój plan: 5 kart dziennie, na twoim poziomie';

  @override
  String paywallFinishBy(String date) {
    return 'Ukończ swoją ścieżkę do $date';
  }

  @override
  String get paywallBilledMonthly => 'płatne co miesiąc';

  @override
  String paywallCancelBefore(String date) {
    return 'Anuluj 24 godziny przed $date i nie płać';
  }

  @override
  String paywallTryFor(String price) {
    return 'Wypróbuj za $price';
  }

  @override
  String get paywallContinue => 'Dalej';

  @override
  String get paywallTrialHowTitle => 'Jak działa darmowy okres';

  @override
  String get paywallCompareTitle => 'Za darmo vs Astute+';

  @override
  String get paywallCompareFree => 'Za darmo';

  @override
  String get paywallCompareDaily => 'Pięć kart dziennie';

  @override
  String get paywallCompareWeekly => 'Książki tygodnia';

  @override
  String get libraryTitle => 'Biblioteka';

  @override
  String libraryBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n książki',
      many: '$n książek',
      few: '$n książki',
      one: '$n książka',
    );
    return '$_temp0';
  }

  @override
  String get libraryMyList => 'Zapisane';

  @override
  String get libraryStarted => 'Rozpoczęte';

  @override
  String get libraryFinished => 'Ukończone';

  @override
  String get libraryEmptyMyList =>
      'Zapisz książkę na jej stronie, by przeczytać ją później.';

  @override
  String get libraryEmptyStarted =>
      'Tu pojawiają się książki, które zaczynasz.';

  @override
  String get libraryEmptyFinished =>
      'Tu pojawiają się książki przeczytane do końca.';

  @override
  String get libraryBrowseBooks => 'Przeglądaj książki';

  @override
  String libraryProfileValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n książki na liście',
      many: '$n książek na liście',
      few: '$n książki na liście',
      one: '1 książka na liście',
      zero: 'Twoje książki i karty',
    );
    return '$_temp0';
  }

  @override
  String get bookAddToList => 'Zapisz na mojej liście';

  @override
  String get bookRemoveFromList => 'Usuń z mojej listy';

  @override
  String get bookAddedToList => 'Zapisano na liście';

  @override
  String get bookRemovedFromList => 'Usunięto z listy';

  @override
  String sjKicker(String subject) {
    return 'Twoja podróż: $subject';
  }

  @override
  String sjIdeasIn(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'idei poznanych: $subject',
      many: 'idei poznanych: $subject',
      few: 'idee poznane: $subject',
      one: 'idea poznana: $subject',
    );
    return '$_temp0';
  }

  @override
  String get sjRight => 'Trafne';

  @override
  String get sjThisWeek => 'Ten tydzień';

  @override
  String get sjToReview => 'Do powtórki';

  @override
  String get sjWeeks => 'Twoje ostatnie osiem tygodni';

  @override
  String get sjWeeksLine => 'Idee poznane w każdym tygodniu';

  @override
  String sjWeeksEmpty(String subject) {
    return 'Przeczytaj kilka kart z $subject, a tu pojawią się twoje tygodnie.';
  }

  @override
  String sjLessons(int done, int total) {
    return '$done z $total lekcji';
  }

  @override
  String get sjContinue => 'Dalej';

  @override
  String get sjFinished => 'Ukończona';

  @override
  String sjReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n idei do powtórki',
      many: '$n idei do powtórki',
      few: '$n idee do powtórki',
      one: 'Jedna idea do powtórki',
    );
    return '$_temp0';
  }

  @override
  String get sjReviewLine => 'Odpowiedz ponownie, zanim wyblakną.';

  @override
  String sjLockedTitle(String subject) {
    return 'Zobacz całą swoją podróż: $subject';
  }

  @override
  String sjLockedLine(String subject) {
    return 'Każdy krok ścieżki, twoja trafność, tygodnie i to, co powtórzyć. Wszystko z $subject.';
  }

  @override
  String get sjUnlock => 'Odblokuj z Astute+';

  @override
  String coursesIndexLine(int subjects, int courses) {
    return 'Tematy: $subjects · kursy: $courses';
  }

  @override
  String coursesSubjectLine(int courses, int lessons) {
    return 'Kursy: $courses · lekcje: $lessons';
  }

  @override
  String get voiceLimitEyebrow => 'Słuchanie';

  @override
  String get voiceLimitFreeTitle => 'To koniec darmowego słuchania na dziś';

  @override
  String get voiceLimitFreeBody =>
      'W darmowym planie słuchasz kilku wiadomości i lekcji dziennie. Z Astute+ możesz słuchać dalej.';

  @override
  String get voiceLimitFreeAction => 'Słuchaj dalej z Astute+';

  @override
  String get voiceLimitNotNow => 'Nie teraz';

  @override
  String get voiceLimitPlusTitle => 'Dziś było naprawdę dużo słuchania';

  @override
  String voiceLimitPlusBody(String when) {
    return 'Słuchanie wróci $when. Wszystko możesz już teraz przeczytać.';
  }

  @override
  String voiceLimitAtTime(String time) {
    return 'o $time';
  }

  @override
  String voiceLimitTomorrowAt(String time) {
    return 'jutro o $time';
  }

  @override
  String get voiceLimitOk => 'Rozumiem';

  @override
  String get voiceUnavailableTitle => 'Słuchanie jest teraz niedostępne';

  @override
  String get voiceUnavailableBody =>
      'Spróbuj ponownie za chwilę. Każdą wiadomość i lekcję możesz tymczasem przeczytać.';

  @override
  String get voiceOfflineTitle => 'Nie można połączyć się z Astute';

  @override
  String get voiceOfflineBody =>
      'Sprawdź połączenie i ponownie stuknij odtwarzanie.';

  @override
  String get voiceTomorrowTitle => 'Słuchanie wróci jutro';

  @override
  String get voiceTomorrowBody =>
      'Z tego połączenia słuchano dziś bardzo dużo. Każdą wiadomość i lekcję możesz tymczasem przeczytać.';

  @override
  String get coursesEmptyTitle => 'Kursy są w drodze';

  @override
  String get coursesEmptyLine =>
      'Piszemy długie kursy do czytania i słuchania. Kursy i książki już na Ciebie czekają.';

  @override
  String get lessonSources => 'Źródła';

  @override
  String get lessonKindRead => 'Czytaj';

  @override
  String get lessonKindListen => 'Słuchaj';

  @override
  String get lessonKindWatch => 'Oglądaj';

  @override
  String coursesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kursu',
      many: '$n kursów',
      few: '$n kursy',
      one: '1 kurs',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lekcji',
      many: '$n lekcji',
      few: '$n lekcje',
      one: '1 lekcja',
    );
    return '$_temp0';
  }

  @override
  String partsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n części',
      many: '$n części',
      few: '$n części',
      one: '1 część',
    );
    return '$_temp0';
  }

  @override
  String lessonsDoneOf(int done, int total) {
    return 'Ukończone lekcje: $done z $total';
  }

  @override
  String doneOf(int done, int total) {
    return 'Ukończone: $done z $total';
  }

  @override
  String hoursLabel(int h) {
    return '$h godz.';
  }

  @override
  String hoursMinutesLabel(int h, int m) {
    return '$h godz. $m min';
  }

  @override
  String get courseStart => 'Zacznij kurs';

  @override
  String get courseStartAgain => 'Zacznij od nowa';

  @override
  String courseContinueLesson(int n) {
    return 'Dalej · Lekcja $n';
  }

  @override
  String get courseListenRest => 'Posłuchaj reszty';

  @override
  String get courseListenAll => 'Posłuchaj kursu';

  @override
  String coursePart(int n) {
    return 'Część $n';
  }

  @override
  String lessonNumberA11y(String title, int n) {
    return '$title, lekcja $n';
  }

  @override
  String get lessonDoneA11y => 'ukończona';

  @override
  String get lessonLockedA11y => 'zablokowana';

  @override
  String get lessonLockedFirst => 'Najpierw ukończ poprzednią lekcję.';

  @override
  String lessonOfTotal(int n, int total) {
    return 'Lekcja $n z $total';
  }

  @override
  String get lessonFinishCourse => 'Ukończ kurs';

  @override
  String get lessonDoneNext => 'Gotowe, dalej';

  @override
  String get lessonListen => 'Posłuchaj tej lekcji';

  @override
  String get audioForward15 => '15 sekund do przodu';

  @override
  String get renewCancelIos =>
      'Odnawia się sama. Anuluj, kiedy chcesz, w Ustawieniach.';

  @override
  String get renewCancelAndroid =>
      'Odnawia się sama. Anuluj, kiedy chcesz, w Google Play.';

  @override
  String learnForShelf(String skill) {
    return 'Do nauki: $skill';
  }

  @override
  String get learnForLine => 'Karty do tego, czego chcesz się nauczyć.';

  @override
  String get libraryForYou => 'Dla ciebie';

  @override
  String get threePicked => 'Wybrane dziś dla ciebie. Około minuty.';

  @override
  String get slotTitle => 'Dzisiejszy wybór';

  @override
  String get slotSame => 'Dziś to samo dla wszystkich.';

  @override
  String get slotPicked => 'Wybrane dziś dla ciebie.';

  @override
  String get slotOpen => 'Otwórz';

  @override
  String get slotWatch => 'Obejrzyj';

  @override
  String slotHead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pytania. Jeden wynik.',
      many: '$n pytań. Jeden wynik.',
      few: '$n pytania. Jeden wynik.',
      one: 'Jedno pytanie. Jeden wynik.',
    );
    return '$_temp0';
  }

  @override
  String get messageHide => 'Ukryj tę wiadomość';

  @override
  String get messageOpen => 'Otwórz';

  @override
  String get messageNotNow => 'Nie teraz';

  @override
  String get playerBack15 => '15 sekund wstecz';

  @override
  String get playerForward15 => '15 sekund do przodu';

  @override
  String get archiveSearchEvery => 'Szukaj we wszystkich kartach';

  @override
  String get crowdTitle => 'Jak odpowiadali czytelnicy';

  @override
  String get crowdTodayTitle => 'Jak odpowiadali dzisiejsi gracze';

  @override
  String get crowdSidesTitle => 'Co mówią inni';

  @override
  String crowdRight(int pct) {
    return '$pct% odpowiedziało dobrze';
  }

  @override
  String crowdAnswers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count odpowiedzi',
      many: '$count odpowiedzi',
      few: '$count odpowiedzi',
      one: '1 odpowiedź',
    );
    return '$_temp0';
  }

  @override
  String crowdPlayers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count graczy dziś',
      many: '$count graczy dziś',
      few: '$count graczy dziś',
      one: '1 gracz dziś',
    );
    return '$_temp0';
  }

  @override
  String crowdFewSoFar(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Na razie odpowiedziało $count czytelników.',
      many: 'Na razie odpowiedziało $count czytelników.',
      few: 'Na razie odpowiedziało $count czytelników.',
      one: 'Na razie odpowiedział 1 czytelnik.',
    );
    return '$_temp0';
  }

  @override
  String crowdPct(int pct) {
    return '$pct%';
  }

  @override
  String get crowdYou => 'Ty';

  @override
  String get crowdRightAnswer => 'Dobra odpowiedź';

  @override
  String get crowdAnswerMark => 'Odpowiedź';

  @override
  String crowdMedian(String value) {
    return 'Środkowa odpowiedź: $value';
  }

  @override
  String crowdAverage(String value) {
    return 'Średnia odpowiedź: $value';
  }

  @override
  String crowdSameSide(int pct) {
    return '$pct% jest po twojej stronie';
  }

  @override
  String get crowdTooLow => 'Za nisko';

  @override
  String get crowdTooHigh => 'Za wysoko';

  @override
  String subjLevelNode(int n) {
    return 'Poziom $n';
  }

  @override
  String subjLevelToNext(int n, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n punktu',
      many: '$n punktów',
      few: '$n punkty',
      one: '1 punkt',
    );
    return '$_temp0 do poziomu $next';
  }

  @override
  String subjLevelRead(String subject) {
    return 'Czytaj: $subject';
  }

  @override
  String get subjLevelDone => 'Gotowe';

  @override
  String subjLevelUpLine(String subject, int n) {
    return '$subject, poziom $n';
  }

  @override
  String subjLevelUpTitle(String tier) {
    return 'Twoja nowa ranga: $tier.';
  }

  @override
  String get subjLevelUpGo => 'Dalej';

  @override
  String get subjTier1 => 'Odkrywca';

  @override
  String get subjTier2 => 'Pasjonat';

  @override
  String get subjTier3 => 'Ekspert';

  @override
  String get subjTier4 => 'Uczony';

  @override
  String get subjTier5 => 'Mistrz';

  @override
  String cardLevelChip(int n) {
    return 'POZ. $n';
  }

  @override
  String dayEndKicker(String day, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kart',
      many: '$n kart',
      few: '$n karty',
      one: '1 karta',
    );
    return '$day · $_temp0';
  }

  @override
  String dayEndAll(String w, int n) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'three': 'Wszystkie trzy przeczytane.',
      'four': 'Wszystkie cztery przeczytane.',
      'five': 'Wszystkie pięć przeczytane.',
      'six': 'Wszystkie sześć przeczytane.',
      'other': 'Przeczytane wszystkie: $n.',
    });
    return '$_temp0';
  }

  @override
  String dayEndSome(int read, int n) {
    return 'Przeczytane karty: $read z $n.';
  }

  @override
  String dayEndRowLevel(int n) {
    return 'poz. $n';
  }

  @override
  String dayEndNextLine(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jeszcze $n punktu: $subject',
      many: 'Jeszcze $n punktów: $subject',
      few: 'Jeszcze $n punkty: $subject',
      one: 'Jeszcze jeden punkt: $subject',
    );
    return '$_temp0';
  }

  @override
  String dayEndNextTier(String tier) {
    return 'i osiągasz rangę: $tier.';
  }

  @override
  String dayEndNextLevel(int n) {
    return 'i osiągasz poziom $n.';
  }

  @override
  String get dayEndGo => 'Do jutra';

  @override
  String get improvingKickerFirst => 'Twój pierwszy tydzień';

  @override
  String get improvingKicker => 'Ostatnie dni';

  @override
  String improvingTitle(String subject) {
    return 'Coraz lepsze odpowiedzi: $subject.';
  }

  @override
  String get improvingTitleAll => 'Odpowiadasz coraz lepiej.';

  @override
  String get improvingOutOf => 'na 10';

  @override
  String improvingDelta(int n, String day) {
    return '+$n od $day';
  }

  @override
  String get improvingCaption => 'poprawne odpowiedzi z ostatnich dni';

  @override
  String get improvingToday => 'Dziś';

  @override
  String get improvingAlso => 'Tu też';

  @override
  String improvingRowOutOf(int n) {
    return '$n na 10';
  }

  @override
  String get improvingGo => 'Dalej';

  @override
  String get weekGoalKicker => 'Ten tydzień';

  @override
  String weekGoalTitle(String w) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'zero': 'Jeszcze ani jednego dnia.',
      'one': 'Jeden dzień z siedmiu.',
      'two': 'Dwa dni z siedmiu.',
      'three': 'Trzy dni z siedmiu.',
      'four': 'Cztery dni z siedmiu.',
      'five': 'Pięć dni z siedmiu.',
      'six': 'Sześć dni z siedmiu.',
      'other': 'Siedem dni z siedmiu.',
    });
    return '$_temp0';
  }

  @override
  String weekGoalNeed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jeszcze $n dnia i tydzień będzie pełny.',
      many: 'Jeszcze $n dni i tydzień będzie pełny.',
      few: 'Jeszcze $n dni i tydzień będzie pełny.',
      one: 'Jeszcze jeden dzień i tydzień będzie pełny.',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalFull => 'Cel tygodnia osiągnięty.';

  @override
  String get weekGoalMissed =>
      'Ten tydzień już nie będzie pełny. W poniedziałek zaczynasz od nowa.';

  @override
  String get weekGoalToday => 'dziś';

  @override
  String weekGoalRun(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pełnego tygodnia z rzędu',
      many: '$n pełnych tygodni z rzędu',
      few: '$n pełne tygodnie z rzędu',
      one: 'Jeden pełny tydzień',
      zero: 'Jeszcze bez pełnego tygodnia',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalRunNext => 'Ten może być następny.';

  @override
  String weekGoalJollies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n zamrożeń. ',
      many: '$n zamrożeń. ',
      few: '$n zamrożenia. ',
      one: '1 zamrożenie. ',
      zero: 'Brak zamrożeń. ',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalJollyHow =>
      'Każde pokrywa opuszczony dzień. Zyskujesz jedno za każdy pełny tydzień.';

  @override
  String get weekGoalGo => 'Dalej';

  @override
  String weekGoalNudgeTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Od jutra $n dnia do pełnego tygodnia',
      many: 'Od jutra $n dni do pełnego tygodnia',
      few: 'Od jutra $n dni do pełnego tygodnia',
      one: 'Jeden dzień do pełnego tygodnia',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalNudgeBody => 'Jutro wystarczy pięć kart.';

  @override
  String get journeyChapterWeekGoal => 'Cel tygodnia';

  @override
  String get journeyChapterLevels => 'Poziomy';

  @override
  String get lessHintTitle => 'Nie dla ciebie?';

  @override
  String lessHintBody(String subject) {
    return 'Przeciągnij w dół. Od jutra mniej kart z $subject.';
  }

  @override
  String get lessHintOk => 'Rozumiem';

  @override
  String lessToast(String subject) {
    return 'Mniej kart z $subject';
  }

  @override
  String get lessToastWhen => 'Od jutra';

  @override
  String understoodLess(String subject) {
    return 'Mniej: $subject.';
  }

  @override
  String understoodMonth(int after, int before) {
    return 'Od jutra około $after miesięcznie zamiast $before. Miejsce zajmą twoje pozostałe tematy.';
  }

  @override
  String get understoodOk => 'Pasuje';

  @override
  String get understoodChange => 'Zmień mieszankę';

  @override
  String get suggestEyebrow => 'W tym tygodniu';

  @override
  String suggestLine(int n, String genre) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Przeczytałeś do końca $n karty o $genre.',
      many: 'Przeczytałeś do końca $n kart o $genre.',
      few: 'Przeczytałeś do końca $n karty o $genre.',
      one: 'Przeczytałeś do końca jedną kartę o $genre.',
    );
    return '$_temp0';
  }

  @override
  String suggestMore(String genre) {
    return 'Więcej: $genre';
  }

  @override
  String get suggestNo => 'Nie, dzięki';

  @override
  String suggestDone(String genre) {
    return 'Od jutra więcej: $genre';
  }

  @override
  String get skillsHubTitle => 'Umiejętności';

  @override
  String get skillsHubLine => 'Nie to, co wiesz, ale co potrafisz.';

  @override
  String get skillsHubTop => 'Najmocniejsza';

  @override
  String skillsHubWeek(String n) {
    return '$n w tym tygodniu';
  }

  @override
  String get skillsHubPick => 'Wybierz, co trenujesz';

  @override
  String get skillMoves => 'Co trenuje';

  @override
  String skillMoveRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kart przeczytanych',
      few: '$n karty przeczytane',
      one: '1 karta przeczytana',
      zero: 'Do odkrycia',
    );
    return '$_temp0';
  }

  @override
  String get skillCards => 'Karty';

  @override
  String get skillBooks => 'Książki do treningu';

  @override
  String get skillBooksStart => 'Zacznij tutaj';

  @override
  String get skillTodayDone => 'Dzisiejszy trening zaliczony.';

  @override
  String get skillTodayMore => 'Trenuj dalej';

  @override
  String get skillMoveNew => 'Jeszcze nie próbowano';

  @override
  String get skillTrain => 'Trenuj 5 minut';

  @override
  String get areaCanDo => 'Co będziesz umieć';

  @override
  String get areaContinue => 'Kontynuuj ścieżkę';

  @override
  String get areaStart => 'Zacznij ścieżkę';

  @override
  String get areaStepDone => 'Gotowe';

  @override
  String get firstPairsTitle => 'Którą otworzysz?';

  @override
  String get firstPairsBody =>
      'Dotknij tej, która cię ciągnie. Cztery szybkie wybory.';

  @override
  String get firstPairsNeither => 'Żadna z nich';

  @override
  String get firstMirrorTitle => 'Oto, co o tobie wiemy';

  @override
  String firstMirrorLoves(String subjects) {
    return 'Ciągnie cię do: $subjects.';
  }

  @override
  String get firstMirrorOpen => 'Wszystko cię ciekawi, więc zaczynamy szeroko.';

  @override
  String get firstMirrorToday =>
      'Twoja dzisiejsza piątka wychodzi od tego. Z każdym dniem czytania jest bliższa tobie.';

  @override
  String get firstMirrorWhen => 'O jakiej porze jutro?';

  @override
  String get firstMirrorFix => 'To nie ja. Zmień';

  @override
  String get skillsPickLine => 'Wybierz, w czym chcesz być lepszy.';

  @override
  String get sixthMore => 'Na piątce się nie kończy.';

  @override
  String get sixthMoreLine =>
      'W zakładce Odkrywaj czekają nowe karty i książki.';

  @override
  String get goalsTitle => 'Kursy';

  @override
  String get goalsLine => 'Każda ma jeden cel, krok po kroku.';

  @override
  String goalStep(int n) {
    return 'Krok $n';
  }

  @override
  String get goalFirst => 'Gdzie jesteś teraz?';

  @override
  String get goalFirstLine => 'Trzy pytania na początek';

  @override
  String get goalProve => 'Sprawdź się';

  @override
  String get goalProveLine => 'Nowe pytania, bez pomocy';

  @override
  String get goalStart => 'Zacznij';

  @override
  String get goalGoOn => 'Dalej';

  @override
  String get goalUnlock => 'Odblokuj wszystkie kursy';

  @override
  String get goalFreeLine =>
      'Pierwszy kurs, który zaczniesz, jest w całości za darmo.';

  @override
  String goalScore(int n, int m) {
    return '$n z $m';
  }

  @override
  String get goalBefore => 'Przedtem';

  @override
  String get goalNow => 'Teraz';

  @override
  String get goalNotYet => 'Jeszcze nie.';

  @override
  String get goalNotYetLine => 'Powtórz kroki i spróbuj nowych pytań.';

  @override
  String get goalAgain => 'Powtórz';

  @override
  String get goalNext => 'Wybierz następny kurs';

  @override
  String get goalReached => 'Cel osiągnięty';

  @override
  String get goalSaid => 'Twoja pierwsza odpowiedź';

  @override
  String get goalTry => 'Wypróbuj';

  @override
  String get goalLater => 'Tydzień później';

  @override
  String get goalLaterLine => 'Żeby sprawdzić, co zostało';

  @override
  String get goalKept => 'Zostało z tobą.';

  @override
  String get hardTitle => 'Większość się myli';

  @override
  String get hardLine => 'A ty?';

  @override
  String get hardRight => 'trafnych odpowiedzi';

  @override
  String get journeySaySure => 'Pewność, którą podajesz';

  @override
  String get journeyAreRight => 'Jak często masz rację';

  @override
  String get newsAsk => 'Zapytaj o tę wiadomość';

  @override
  String get newsAskMatters => 'Dlaczego to ważne?';

  @override
  String get newsAskNext => 'Co dalej?';

  @override
  String get newsAskMe => 'Co to zmienia dla mnie?';

  @override
  String get newsAskMore => 'Zapytaj o coś jeszcze…';

  @override
  String get newsAskNote => 'Napisane przez AI. Może się mylić.';

  @override
  String lessonUpNext(int n, int total) {
    return 'Dalej · Lekcja $n z $total';
  }

  @override
  String firstDayOfGoal(String n, String goal) {
    return '$n z $goal';
  }

  @override
  String get aiWordsTitle => 'Możemy wysłać to do Claude?';

  @override
  String get aiWordsBody =>
      'To, co piszesz, trafia do Claude, AI firmy Anthropic, bez twojego imienia. Do notatki tygodnia trafiają też twoje liczby z tygodnia. Zmienisz to w każdej chwili: Profil → Ustawienia.';

  @override
  String get aiWordsYes => 'Tak, wyślij';

  @override
  String get aiWordsRow => 'Pytania do AI';

  @override
  String get aiWordsRowLine =>
      'To, co piszesz do asystenta, i twoje liczby do notatki tygodnia trafiają do Claude, AI firmy Anthropic. Nigdy twoje imię.';

  @override
  String get perkListenTitle => 'Słuchaj zamiast czytać';

  @override
  String get perkListenLine =>
      'Pięć kart dnia i książki, czytane po angielsku, także przy zablokowanym ekranie.';

  @override
  String paywallFiveDiff(int n) {
    return 'Za darmo dobieramy dla ciebie $n z 5. Z Astute+ wszystkie 5.';
  }

  @override
  String get paywallListenTitle => 'Słuchaj wszystkich pięciu,\ncodziennie.';

  @override
  String get paywallListenMark => 'wszystkich pięciu,';

  @override
  String get paywallListenLine =>
      'Za darmo pierwsza karta dnia. Z Astute+ wszystkie pięć i książki.';

  @override
  String get paywallAskTitle => 'Każda karta,\nwyjaśniona.';

  @override
  String get paywallAskMark => 'wyjaśniona.';

  @override
  String get paywallAskLine =>
      'Odpowiada AI: prostymi słowami, z obu stron albo na twoje pytanie.';

  @override
  String get paywallBooksTitle => 'Każda książka,\nw 15 minut.';

  @override
  String get paywallBooksMark => '15 minut.';

  @override
  String get paywallBooksLine =>
      'Za darmo książki tygodnia. Z Astute+ wszystkie, do czytania lub słuchania.';

  @override
  String get restoreShort => 'Przywróć';

  @override
  String get termsShort => 'Warunki';

  @override
  String get privacyShort => 'Prywatność';

  @override
  String get playerOptions => 'Więcej opcji';

  @override
  String get playerAtEnd => 'Na końcu';

  @override
  String get playerAtTheEnd => 'Na końcu';

  @override
  String get playerQueue => 'Kolejka';

  @override
  String get playerUpNext => 'Następnie';

  @override
  String get playerNothingNext => 'Potem już nic';

  @override
  String playerItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nagrania',
      many: '$n nagrań',
      few: '$n nagrania',
      one: '1 nagranie',
    );
    return '$_temp0';
  }

  @override
  String get playerAutoplay => 'Automatycznie';

  @override
  String get playerPlayNow => 'Odtwórz teraz';

  @override
  String get playerPlayNext => 'Odtwórz jako następne';

  @override
  String get playerRemove => 'Usuń z kolejki';

  @override
  String get playerRestart => 'Odtwórz od początku';

  @override
  String get playerQueueEmpty => 'Dodaj lekcje przez „Odtwórz jako następne”.';

  @override
  String get playerCourseEnds => 'Tu kończy się kurs.';

  @override
  String get playerStarted => 'rozpoczęte';

  @override
  String get playerSleepTimer => 'Uśpienie';

  @override
  String playerStopsIn(String time) {
    return 'Stop za $time';
  }

  @override
  String get playerSleepLine =>
      'Głos cichnie. Potem wracasz w to samo miejsce.';

  @override
  String get playerSleepOff => 'Wyłączony';

  @override
  String get playerSleepTurnOff => 'Wyłącz';

  @override
  String get playerMinUnit => 'min';

  @override
  String get playerHourUnit => 'godzina';

  @override
  String playerMinutesSaid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minuty',
      many: '$n minut',
      few: '$n minuty',
      one: '1 minuta',
    );
    return '$_temp0';
  }

  @override
  String get playerHourSaid => '1 godzina';

  @override
  String get playerEndLesson => 'Koniec tej lekcji';

  @override
  String get playerEndPart => 'Koniec tej części';

  @override
  String get playerEndPartShort => 'Na końcu';

  @override
  String playerLessonIn(int n, String course) {
    return 'Lekcja $n · $course';
  }

  @override
  String get courseInProgress => 'W TRAKCIE';

  @override
  String get cardHint => 'PODPOWIEDŹ';

  @override
  String get recordShareTitle => 'Udostępnij swoją historię';

  @override
  String get recordSharePrivate => 'Twoje odpowiedzi widzisz tylko ty';

  @override
  String get recordCardHead => 'MOJA HISTORIA';

  @override
  String recordSaid(String pct) {
    return 'Moja pewność $pct';
  }

  @override
  String recordRight(String pct) {
    return 'Moja trafność $pct';
  }

  @override
  String recordEven(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Z dokładnością do $n punktu',
      many: 'Z dokładnością do $n punktów',
      few: 'Z dokładnością do $n punktów',
      one: 'Z dokładnością do 1 punktu',
    );
    return '$_temp0';
  }

  @override
  String recordOver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'O $n punktu zbyt pewnie',
      many: 'O $n punktów zbyt pewnie',
      few: 'O $n punkty zbyt pewnie',
      one: 'O 1 punkt zbyt pewnie',
    );
    return '$_temp0';
  }

  @override
  String recordUnder(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'O $n punktu zbyt niepewnie',
      many: 'O $n punktów zbyt niepewnie',
      few: 'O $n punkty zbyt niepewnie',
      one: 'O 1 punkt zbyt niepewnie',
    );
    return '$_temp0';
  }

  @override
  String recordCalls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n odpowiedzi',
      many: '$n odpowiedzi',
      few: '$n odpowiedzi',
      one: '1 odpowiedź',
    );
    return '$_temp0';
  }

  @override
  String recordMissing(String what) {
    return 'Wciąż mi umyka: $what';
  }

  @override
  String recordShareWords(String calls, int said, int right, String verdict) {
    return 'Mój osąd w liczbach ($calls):\n\nMoja pewność: $said%.\nMoja trafność: $right%.\n$verdict.\n\nA twój, jak blisko by był?';
  }

  @override
  String get notifyDailyName => 'Karty na dziś';

  @override
  String get notifyDailyLine => 'Przypomnienie, że twoja piątka jest gotowa.';

  @override
  String get notifyVoiceName => 'Lekcje czytane na głos';

  @override
  String get notifyVoiceLine => 'To, co gra, i przyciski.';

  @override
  String get firstDaysTitle => 'Twoje pierwsze dni';

  @override
  String get firstDaysBest => 'Najlepsza karta do tej pory';

  @override
  String get firstOfferPlusLineAi =>
      'Wszystkie pięć kart wybrane dla ciebie, wszystkie kursy, książki w 15 minut i asystent do każdej karty.';

  @override
  String get skillsAskLine =>
      'W zakładce Odkrywaj znajdziesz do tego karty i książki. Zmienisz to w każdej chwili w Profilu.';

  @override
  String get sixthCourseFree => 'Pierwszy kurs jest za darmo.';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String pathChapterOf(int n, int total) {
    return 'Rozdział $n z $total';
  }

  @override
  String pathStepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kroku',
      many: '$n kroków',
      few: '$n kroki',
      one: '1 krok',
    );
    return '$_temp0';
  }

  @override
  String pathMoreSteps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jeszcze $n kroku',
      many: 'Jeszcze $n kroków',
      few: 'Jeszcze $n kroki',
      one: 'Jeszcze 1 krok',
    );
    return '$_temp0';
  }

  @override
  String pathQuestionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pytania',
      many: '$n pytań',
      few: '$n pytania',
      one: '1 pytanie',
    );
    return '$_temp0';
  }

  @override
  String get pathCheck => 'Sprawdź się';

  @override
  String get pathWalked => 'Masz za sobą całą ścieżkę.';

  @override
  String get pathFreeNote => 'Pierwszy krok każdej ścieżki jest za darmo.';

  @override
  String get pathOpenAll => 'Otwórz wszystkie ścieżki';

  @override
  String get pathStepDone => 'Krok zaliczony.';

  @override
  String get pathChapterDone => 'Rozdział zaliczony.';

  @override
  String get pathBack => 'Wróć do ścieżki';

  @override
  String pathStepMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Jeszcze $n karty w tym kroku',
      many: 'Jeszcze $n kart w tym kroku',
      few: 'Jeszcze $n karty w tym kroku',
      one: 'Jeszcze jedna karta w tym kroku',
    );
    return '$_temp0';
  }

  @override
  String get pathStepMoreLine =>
      'Z Astute+ każda ścieżka jest twoja, od pierwszego kroku do ostatniego.';

  @override
  String get pathCheckAll => 'Wszystko zostało ci w głowie.';

  @override
  String get pathCheckMost => 'Większość została ci w głowie.';

  @override
  String get pathCheckSome =>
      'Coś ci uciekło. Przeczytaj rozdział jeszcze raz i spróbuj z innymi pytaniami.';

  @override
  String get pathCheckAgain => 'Spróbuj z innymi pytaniami';

  @override
  String get yourPaths => 'Twoje ścieżki';

  @override
  String get everyPath => 'Wszystkie ścieżki';

  @override
  String get booksAndCourses => 'Książki i kursy';

  @override
  String get craftingFive => 'Wybieram twoje pierwsze pięć…';

  @override
  String get giftEndRight => 'trafnych odpowiedzi';

  @override
  String giftEndSubjects(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'tematów',
      many: 'tematów',
      few: 'tematy',
      one: 'temat',
    );
    return '$_temp0';
  }

  @override
  String get giftLossBooks =>
      'Darmowe książki tygodnia i twój pierwszy kurs. Reszta zostaje w Astute+.';

  @override
  String get topTenTitle => 'Dziesiątka Astute';

  @override
  String get topTenLine => 'Dziesięć, które pokazujemy znajomym najpierw.';

  @override
  String get topTenLineMonday =>
      'Dziesięć, które pokazujemy znajomym. Nowe co poniedziałek.';

  @override
  String get topTenAllRead => 'Wszystkie dziesięć przeczytane.';

  @override
  String get topTenAllReadMonday =>
      'Wszystkie dziesięć przeczytane. W poniedziałek dziesięć nowych.';

  @override
  String dailyTomorrow(String what) {
    return 'Jutro: $what';
  }

  @override
  String pathFirst(String step) {
    return 'Najpierw: $step.';
  }

  @override
  String get pathFirstLine =>
      'W planie darmowym każdy krok otwiera się, gdy skończysz poprzedni. Z Astute+ możesz przeskoczyć dalej.';

  @override
  String get pathSkipAhead => 'Przeskocz dalej z Astute+';

  @override
  String get booksOfTheWeek => 'Książki tygodnia';

  @override
  String get booksNewMonday => 'Nowe w każdy poniedziałek';

  @override
  String threeGotWrong(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said z $of się pomyliło',
      zero: 'Wszyscy inni też trafili',
    );
    return '$_temp0';
  }

  @override
  String threeGotWrongToo(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said z $of też się pomyliło',
      zero: 'Wszyscy inni trafili',
    );
    return '$_temp0';
  }

  @override
  String threeCloserThan(int beaten, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      beaten,
      locale: localeName,
      other: 'Bliżej niż $said z $of',
      zero: 'Wszyscy inni byli bliżej',
    );
    return '$_temp0';
  }

  @override
  String get threeAmongFirst => 'Odpowiadasz dziś jako jedna z pierwszych osób';

  @override
  String get widgetStreakTitle => 'Dni serii';

  @override
  String get nudgeAnswerTitle => 'Jest już odpowiedź';

  @override
  String get trialEndEyebrow => 'Twoje darmowe dni się skończyły';

  @override
  String courseNextIn(String subject) {
    return 'Następny kurs: $subject';
  }

  @override
  String get courseAnother => 'Wybierz inny';

  @override
  String get pathLabel => 'Ścieżka';

  @override
  String chaptersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rozdziału',
      many: '$n rozdziałów',
      few: '$n rozdziały',
      one: '1 rozdział',
    );
    return '$_temp0';
  }

  @override
  String pathStepOf(int at, int of) {
    return 'Krok $at z $of';
  }

  @override
  String get pathNextStep => 'Następny krok';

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
  String get startReadySilent => 'Wyłączone';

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
  String get pathWhole => 'Cała ścieżka';

  @override
  String get pathWhereYouAre => 'Wróć tam, gdzie jesteś';

  @override
  String get pathNextTopic => 'Następny temat';

  @override
  String pathTopicOf(int n, int total) {
    return 'Temat $n z $total';
  }

  @override
  String get lessonDraft => 'Ta lekcja jeszcze powstaje.';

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
