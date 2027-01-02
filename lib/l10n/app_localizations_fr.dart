// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'Astute';

  @override
  String get plusName => 'Astute+';

  @override
  String get tabToday => 'Aujourd\'hui';

  @override
  String get tabExplore => 'Explorer';

  @override
  String get tabProfile => 'Profil';

  @override
  String couldNotSignInCarryOn(String label) {
    return 'Connexion avec $label impossible. Tu peux continuer sans compte.';
  }

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours',
      one: '$n jour',
    );
    return '$_temp0';
  }

  @override
  String get freezeKeptStreak => 'Un joker a sauvé la série';

  @override
  String countWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'une',
      '2': 'deux',
      '3': 'trois',
      '4': 'quatre',
      '5': 'cinq',
      '6': 'six',
      '7': 'sept',
      '8': 'huit',
      '9': 'neuf',
      '10': 'dix',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String dayTitle(int n) {
    return 'Jour $n';
  }

  @override
  String shelfEyebrow(String word) {
    return 'LES $word DU JOUR';
  }

  @override
  String get tapToFlip => 'TOUCHE POUR RETOURNER';

  @override
  String get shareThisCard => 'Partager cette carte';

  @override
  String get removeFromSaved => 'Retirer des gardées';

  @override
  String get saveThisPill => 'Garder cette carte';

  @override
  String get shareThisPill => 'Partager cette carte';

  @override
  String get share => 'Partager';

  @override
  String cardOf(int k, int n) {
    return 'Carte $k sur $n';
  }

  @override
  String tomorrowsFiveOpenIn(String when) {
    return 'Les cinq de demain · dans $when';
  }

  @override
  String topicOpensTomorrow(String topic, String when) {
    return 'Demain : $topic · dans $when';
  }

  @override
  String get exploreTodaysBest => 'Explorer le meilleur du jour';

  @override
  String magicUnlock(int days) {
    return 'Essaie $days jours gratuits';
  }

  @override
  String get getPlus => 'Passe à Astute+';

  @override
  String nothingInYet(String subject) {
    return 'Rien encore dans $subject.';
  }

  @override
  String get here => 'cette section';

  @override
  String get todaysShelf => 'L\'étagère du jour';

  @override
  String get sameForEveryone => 'La même pour tous, et seulement aujourd\'hui';

  @override
  String becauseSitsAtFull(String name) {
    return 'Parce que $name est au maximum';
  }

  @override
  String get olderFromTurnedUp =>
      'Des cartes plus anciennes des sujets que tu as montés';

  @override
  String moreOn(String name) {
    return 'Encore sur $name';
  }

  @override
  String get subjectReadMost => 'Le sujet que tu as le plus lu';

  @override
  String monthOf(String name) {
    return 'Un mois de $name';
  }

  @override
  String get somewhereToStart =>
      'Un point de départ qui n\'est pas aujourd\'hui';

  @override
  String get searchEveryCard => 'Chercher dans toutes les cartes';

  @override
  String nothingForYet(String query) {
    return 'Rien encore pour « $query ».';
  }

  @override
  String matching(int n) {
    return '$n trouvées';
  }

  @override
  String get all => 'Tout';

  @override
  String get theArchive => 'L\'archive';

  @override
  String results(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n résultats',
      one: '$n résultat',
    );
    return '$_temp0';
  }

  @override
  String cardsTapADay(int n) {
    return '$n cartes. Touche un jour pour l\'ouvrir.';
  }

  @override
  String get whatYouHaveCovered => 'Ce que tu as couvert';

  @override
  String searchNCards(int n) {
    return 'Chercher dans $n cartes';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String nCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes',
      one: '$n carte',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => 'Hier';

  @override
  String get noPillsMatchFilter =>
      'Aucune carte ne correspond encore à ce filtre.';

  @override
  String nothingForTryTopic(String query) {
    return 'Rien pour « $query ». Essaie un sujet.';
  }

  @override
  String get saved => 'Gardées';

  @override
  String get removedFromSaved => 'Retirée des gardées.';

  @override
  String get undo => 'Annuler';

  @override
  String get nothingKeptYet => 'Rien de gardé pour l\'instant';

  @override
  String nInTopic(int n, String topic) {
    return '$n en $topic';
  }

  @override
  String get keepTheOnesYoullUse => 'Garde celles que tu utiliseras vraiment';

  @override
  String get backToTodaysFive => 'Retour aux cinq du jour';

  @override
  String get archive => 'Archive';

  @override
  String get yourWeek => 'Ta semaine';

  @override
  String get nothingThisWeekYet =>
      'Rien encore cette semaine. Cinq cartes la lancent.';

  @override
  String keptDaysOfSeven(int days) {
    return 'Tenue — $days jours sur sept.';
  }

  @override
  String daysOfSevenFiveKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours sur sept.',
      one: '$days jour sur sept.',
    );
    return '$_temp0 Cinq, et la semaine est tenue.';
  }

  @override
  String get howSureAgainstHowRight =>
      'Ta certitude, face à tes réponses justes';

  @override
  String get sureAndWrong => 'Sûr, et faux';

  @override
  String get worthGoingBackTo =>
      'Celles sur lesquelles revenir. Se tromper sur une chose dont on était sûr est le seul moyen bon marché de découvrir ce que l\'on croit vraiment.';

  @override
  String get whereThisIsGoing => 'Où cela mène';

  @override
  String ofNRight(int n) {
    return 'sur $n justes';
  }

  @override
  String get sayHowSureOnMore =>
      'Dis à quel point tu es sûr sur quelques-unes de plus, et l\'app te dira ce que vaut cette certitude.';

  @override
  String confidenceOff(int gap) {
    return 'Ta certitude était à $gap points de ce que tu savais vraiment.';
  }

  @override
  String confidenceClosing(int gap, int before) {
    return 'Ta certitude était décalée de $gap points, contre $before la semaine dernière. L\'écart se referme.';
  }

  @override
  String confidenceOpened(int gap, int before) {
    return 'Ta certitude était décalée de $gap points, contre $before la semaine dernière. L\'écart s\'est creusé.';
  }

  @override
  String nextRung(String name) {
    return 'Suivant : $name';
  }

  @override
  String youSaidPercentSure(int n) {
    return 'Tu étais sûr à $n %';
  }

  @override
  String rungName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Jour un',
      'reading': 'Lecture',
      'answering': 'Réponse',
      'saying_how_sure': 'Dire sa certitude',
      'calibrated': 'Calibré',
      'holding': 'Retenue',
      'sharp': 'Affûté',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String rungClaim(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Tout le monde commence ici.',
      'reading': 'L\'habitude est lancée.',
      'answering': 'Tu t\'engages avant de retourner la carte.',
      'saying_how_sure': 'Tu mets un chiffre sur ce que tu crois savoir.',
      'calibrated': 'Ce que tu dis savoir, tu le sais.',
      'holding': 'Ça reste avec toi des semaines plus tard.',
      'sharp': 'Sûr quand il le faut, et juste quand tu l\'es.',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String stepRead(int n) {
    return 'encore $n cartes à lire';
  }

  @override
  String stepAnswer(int n) {
    return 'encore $n cartes à répondre';
  }

  @override
  String stepJudge(int n) {
    return 'encore $n réponses avec ta certitude';
  }

  @override
  String stepHold(int n) {
    return 'encore $n cartes à retenir';
  }

  @override
  String stepGap(int gap, int target) {
    return 'ta certitude est décalée de $gap points — $target suffit';
  }

  @override
  String stepBeforeJudged(int n) {
    return 'encore $n réponses avant que l\'app juge ta certitude';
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
      'curiosity': 'Curiosité',
      'observation': 'Observation',
      'method': 'Méthode',
      'judgement': 'Jugement',
      'insight': 'Perspicacité',
      'discernment': 'Discernement',
      'acumen': 'Sagacité',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get levelUpTitle => 'Nouveau niveau';

  @override
  String levelUpGain(String skill, String n) {
    return 'Ta plus forte progression cette semaine : $skill, $n';
  }

  @override
  String levelUpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n réponses jusqu\'ici.',
      one: '$n réponse jusqu\'ici.',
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
      other: '$n points avant $level',
      one: '$n point avant $level',
    );
    return '$_temp0';
  }

  @override
  String levelAnswersTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n réponses avant $level',
      one: '$n réponse avant $level',
    );
    return '$_temp0';
  }

  @override
  String get levelTop => 'Le plus haut niveau';

  @override
  String get levelShareTitle => 'Partage ton niveau';

  @override
  String get signOutQuestion => 'Se déconnecter ?';

  @override
  String get signOutBody =>
      'Ta série, tes cartes gardées et ton historique restent sur ton compte. Ceci les efface de cet appareil.';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deletingAccount => 'Suppression du compte…';

  @override
  String get deleteAccountQuestion => 'Supprimer ton compte ?';

  @override
  String deleteAccountBody(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'l’abonnement se gère dans les réglages de l’App Store.',
      'google': 'l’abonnement se gère dans Google Play, sous Paiements et abonnements.',
      'other': 'l’abonnement se gère dans la boutique où tu l’as acheté.',
    });
    return 'Ton compte et sa sauvegarde sont supprimés définitivement, et cet appareil repart de zéro. Astute+ n’est pas résilié pour autant : $_temp0';
  }

  @override
  String get deleteAccountConfirm => 'Supprimer définitivement';

  @override
  String get accountDeleted => 'Ton compte a été supprimé.';

  @override
  String get couldNotDeleteAccount =>
      'Impossible de supprimer le compte. Réessaie dans un instant.';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get signedInRecordOnAccount =>
      'Connecté. Ta série et ton historique sont maintenant sur ton compte.';

  @override
  String couldNotSignInWith(String label) {
    return 'Connexion avec $label impossible.';
  }

  @override
  String get signInNotAvailableBuild =>
      'La connexion n\'est pas disponible dans cette version.';

  @override
  String get startOverQuestion => 'Tout recommencer ?';

  @override
  String get startOverBody =>
      'Efface tout sur cet appareil — série, cartes gardées, réponses, ton historique de jugements, sujets et forfait — et rouvre l\'introduction.';

  @override
  String get wipeIt => 'Effacer';

  @override
  String get yourRecord => 'Ton historique';

  @override
  String get profileTodayFive => 'Les cinq du jour';

  @override
  String profileTodayOf(int read, int of) {
    return '$read sur $of';
  }

  @override
  String profileTodayToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n à lire',
      one: '$n à lire',
    );
    return '$_temp0';
  }

  @override
  String get profileJourneyScores => 'Tous tes scores, semaine après semaine';

  @override
  String profileInARowLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jours d\'affilée',
      one: 'jour d\'affilée',
    );
    return '$_temp0';
  }

  @override
  String get profileWeekTitle => '7 derniers jours';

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
  String get appearance => 'Apparence';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeSystem => 'Système';

  @override
  String get yourTopics => 'Tes sujets';

  @override
  String get edit => 'Modifier';

  @override
  String get howWellYouKnowYourself => 'À quel point tu te connais';

  @override
  String get journeyButtonLine =>
      'Ton niveau, les coups que tu rates encore, ta semaine en questions';

  @override
  String get isTheGapClosing => 'L\'écart se referme-t-il ?';

  @override
  String get movesYouKeepMissing => 'Les coups que tu rates encore';

  @override
  String get dailyNudge => 'Rappel quotidien';

  @override
  String everyDayAt(String time) {
    return 'Chaque jour à $time';
  }

  @override
  String get yourFivePillsBeforeCoffee =>
      'Tes 5 cartes, avant le premier café.';

  @override
  String get browserOnlySpeaksOpen =>
      'Un navigateur ne parle que lorsqu\'il est ouvert, il faut donc la version téléphone.';

  @override
  String get nudgeOff => 'Rappel désactivé.';

  @override
  String nudgeOnEveryDayAt(String time) {
    return 'Rappel activé, chaque jour à $time.';
  }

  @override
  String get nudgeOnSystemSaidNo =>
      'Rappel activé, mais le système a refusé. Active les notifications d\'Astute dans les réglages.';

  @override
  String get nudgeOnNeedsPhone =>
      'Rappel activé. La livraison demande la version téléphone.';

  @override
  String savedN(int n) {
    return 'Gardées · $n';
  }

  @override
  String get yourCards => 'Tes cartes';

  @override
  String get emptyLikedHint => 'Maintiens une carte que tu aimes';

  @override
  String get emptySavedHint => 'Touche le marque-page d\'une carte';

  @override
  String get lastSevenDays => '7 derniers jours';

  @override
  String get accountSection => 'Compte';

  @override
  String get aboutSection => 'À propos';

  @override
  String get manageSubscription => 'Gérer l\'abonnement';

  @override
  String get howPillsAreWritten => 'Comment nous écrivons les cartes';

  @override
  String get howTitle => 'Chaque carte ici est écrite par un modèle d\'IA.';

  @override
  String get howIntro =>
      'Nous préférons le dire d\'emblée plutôt que tu le découvres. Voici comment une carte arrive jusqu\'à toi.';

  @override
  String get howStep1Title => 'Écrite avec l’IA';

  @override
  String get howStep1Line =>
      'Chaque carte suit une seule consigne : une question qui vaut la peine, une réponse qui dit pourquoi, et un réflexe à réutiliser.';

  @override
  String get howStep2Title => 'Sourcée, puis relue par un critique';

  @override
  String get howStep2Line =>
      'Chaque carte dit d’où viennent ses faits, et trois sur quatre mènent à l’original d’un toucher, pour que tu puisses vérifier toi-même. La plupart sont relues par un second modèle qui joue le critique, et ce qu’il ne peut confirmer va sur une liste qu’une personne vérifie. Cette liste n’est pas encore vide.';

  @override
  String get howStep3Title => 'Cinq, distribuées chaque matin';

  @override
  String get howStep3Line =>
      'Parmi les sujets que tu as choisis, des cartes que tu n’as pas encore lues. Une que tu as réussie revient plus tard, pour voir si elle est restée.';

  @override
  String get howStep4Title => 'Gardée honnête par les lecteurs';

  @override
  String get howStep4Line =>
      'Quand assez de lecteurs disent qu\'une carte est fausse, elle n\'est plus distribuée tant qu\'une personne ne l\'a pas vérifiée.';

  @override
  String get howReportTitle => 'Tu as trouvé une erreur ?';

  @override
  String get howReportLine =>
      'Touche le drapeau à côté de la source d\'une carte pour la signaler.';

  @override
  String get howFoot =>
      'Nous lisons chaque signalement, et nous préférons corriger une carte plutôt que la défendre.';

  @override
  String get howCoverCredit =>
      'Couvertures des livres via Open Library, © leurs éditeurs.';

  @override
  String get signingIn => 'Connexion…';

  @override
  String get signInWithApple => 'Se connecter avec Apple';

  @override
  String get signInWithGoogle => 'Se connecter avec Google';

  @override
  String acrossNAnswersHowSure(int n) {
    return 'Sur $n réponses, tu as dit à quel point tu étais sûr. Voici ce qui s\'est passé.';
  }

  @override
  String get perfectlyCalibratedLine =>
      'Une personne parfaitement calibrée a raison 70 % du temps quand elle dit 70 %.';

  @override
  String get notEnoughAnswersYet => 'Pas encore assez de réponses';

  @override
  String get confidenceMatchesAccuracy =>
      'Ta certitude correspond à ta précision';

  @override
  String overconfidentBy(int points) {
    return 'Tu es trop sûr de $points points';
  }

  @override
  String underconfidentBy(int points) {
    return 'Tu es trop peu sûr de $points points';
  }

  @override
  String saidPercent(int n) {
    return 'Dit $n %';
  }

  @override
  String rightPercentOf(int pct, int right, int count) {
    return 'juste à $pct % ($right sur $count)';
  }

  @override
  String moreOfThisToCome(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'encore $n contextes à venir',
      one: 'encore $n contexte à venir',
    );
    return '$_temp0';
  }

  @override
  String get seeEveryPrincipleWithPlus =>
      'Voir chaque principe avec Astute plus';

  @override
  String moreBeingTracked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de plus suivis',
      one: '$n de plus suivi',
    );
    return '$_temp0';
  }

  @override
  String get shareMyRecord => 'Partager mon historique';

  @override
  String lastCallsAgainstFirst(int n) {
    return 'Tes $n dernières réponses, face aux $n premières';
  }

  @override
  String closedByPoints(int n) {
    return 'Refermé de $n points';
  }

  @override
  String openedByPoints(int n) {
    return 'Creusé de $n points';
  }

  @override
  String get holdingSteady => 'Stable';

  @override
  String get measurementRunningPlus =>
      'La mesure est en cours. Astute+ te montre dans quel sens elle va.';

  @override
  String firstN(int n) {
    return '$n premières';
  }

  @override
  String lastN(int n) {
    return '$n dernières';
  }

  @override
  String get trackingMoreClosely =>
      'Ta certitude suit ta précision de plus près qu\'avant.';

  @override
  String get distanceHasGrown =>
      'L\'écart a grandi. Ça vaut le coup de ralentir avant de t\'engager.';

  @override
  String get noRealMovementYet =>
      'Pas encore de vrai mouvement. Ça prend des semaines, pas des jours.';

  @override
  String get seeWhichWay => 'VOIR DANS QUEL SENS';

  @override
  String get spotOn => 'pile';

  @override
  String pointsOver(int n) {
    return '$n de trop';
  }

  @override
  String pointsUnder(int n) {
    return '$n de moins';
  }

  @override
  String get plusNameCaps => 'ASTUTE+';

  @override
  String trialDaysFree(int days) {
    return '$days jours gratuits';
  }

  @override
  String get seeThePlans => 'Voir les forfaits';

  @override
  String get recordStartsToday => 'Ton historique commence aujourd\'hui.';

  @override
  String dayWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String pillReadWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'cartes lues',
      one: 'carte lue',
    );
    return '$_temp0';
  }

  @override
  String nPillsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes lues',
      one: '$n carte lue',
    );
    return '$_temp0';
  }

  @override
  String nWeeksKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n semaines tenues',
      one: '$n semaine tenue',
    );
    return '$_temp0';
  }

  @override
  String nComingBack(int n) {
    return '$n qui reviennent';
  }

  @override
  String nFreezesInHand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jokers en réserve',
      one: '$n joker en réserve',
    );
    return '$_temp0';
  }

  @override
  String get freePlan => 'Forfait gratuit';

  @override
  String get welcomeBack => 'Bon retour';

  @override
  String get comebackTitle => 'Content de te revoir.';

  @override
  String get comebackStillYours => 'Toujours à toi';

  @override
  String bestStreakStillRecord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours restent',
      one: 'Un jour reste',
    );
    return '$_temp0 ton record. Lis les cinq du jour et le compteur repart de un.';
  }

  @override
  String stillMostKeptTopic(String topic) {
    return '$topic reste le sujet que tu gardes le plus';
  }

  @override
  String cardsDueBackToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes que tu avais justes reviennent aujourd\'hui',
      one: '$n carte que tu avais juste revient aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get startAgainWithTodaysFive => 'Repartir avec les cinq du jour';

  @override
  String moveMyReminderTo(String time) {
    return 'Déplacer mon rappel à $time';
  }

  @override
  String dailyNudgeMovedTo(String time) {
    return 'Rappel quotidien déplacé à $time.';
  }

  @override
  String get reminderAskTitle => 'À quelle heure veux-tu ton rappel ?';

  @override
  String get reminderAskLine =>
      'Une notification par jour, avec une question tirée de tes cartes.';

  @override
  String get reminderAskTrialLine =>
      'On te préviendra deux jours avant la fin de ton essai.';

  @override
  String get reminderAskMorning => 'Le matin';

  @override
  String get reminderAskLunch => 'À midi';

  @override
  String get reminderAskEvening => 'Le soir';

  @override
  String get reminderAskOther => 'Une autre heure';

  @override
  String get reminderAskPick => 'À toi de choisir';

  @override
  String get reminderAskUsual => 'Quand tu lis d’habitude';

  @override
  String get reminderAskYes => 'Rappelle-moi';

  @override
  String get reminderAskNotNow => 'Pas maintenant';

  @override
  String get placeAskTitle => 'Des cartes sur l\'endroit où tu vis';

  @override
  String get placeAskLine =>
      'De temps en temps, Astute te distribuera une carte sur l\'endroit où tu vis — son histoire, sa science, ses surprises.';

  @override
  String get placeOnlyCity =>
      'Seule ta ville est conservée, jamais ta position exacte.';

  @override
  String get placeAskPreviewLine => 'Près de toi · Modène';

  @override
  String get placeAskPreviewQuestion => 'La Ghirlandina penche. De combien ?';

  @override
  String get placeAskYes => 'Utiliser ma position';

  @override
  String get placeAskNotNow => 'Pas maintenant';

  @override
  String get placeRowTitle => 'Où tu vis';

  @override
  String get placeRowOff => 'Désactivé';

  @override
  String get placeRowOffLine =>
      'Active-le pour recevoir des cartes sur l\'endroit où tu vis.';

  @override
  String get placeSwitchOn => 'Activer';

  @override
  String get placeUseNow => 'Utiliser ma position maintenant';

  @override
  String get placeRemove => 'Supprimer';

  @override
  String placeSetTo(String place) {
    return 'Où tu vis : $place';
  }

  @override
  String get placeRemoved =>
      'Supprimé. Astute ne conserve plus l\'endroit où tu vis.';

  @override
  String get placeNotFound =>
      'Impossible de savoir où tu es pour l\'instant. Astute réessaiera un autre jour.';

  @override
  String get placeDeniedNote =>
      'Pas de souci. Tu peux l\'activer quand tu veux dans Profil.';

  @override
  String get placeServicesOff =>
      'La localisation est désactivée sur ce téléphone. Active-la dans les réglages, puis réessaie.';

  @override
  String get placeNotHere => 'Cet appareil ne peut pas dire où tu es.';

  @override
  String get notifSettingsTitle => 'Notifications désactivées pour Astute';

  @override
  String get notifSettingsBody =>
      'Ton téléphone ne demande qu\'une fois. Autorise les notifications dans les réglages et tes cinq arriveront chaque jour.';

  @override
  String get placeSettingsTitle => 'Localisation désactivée pour Astute';

  @override
  String get placeSettingsBody =>
      'Pour recevoir des cartes sur l\'endroit où tu vis, autorise Astute à utiliser ta position dans les réglages. Seule ta ville est conservée.';

  @override
  String get placeSettingsOpen => 'Ouvrir les réglages';

  @override
  String trialWarningTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ton essai Astute+ se termine dans $days jours.',
      one: 'Ton essai Astute+ se termine demain.',
      zero: 'Ton essai Astute+ se termine aujourd\'hui.',
    );
    return '$_temp0';
  }

  @override
  String trialWarningBody(String date, String price, String path) {
    return 'Le $date, ton année d\'abonnement démarre à $price. Pour continuer, tu n\'as rien à faire. Pour résilier : $path.';
  }

  @override
  String trialEndsNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ton essai se termine dans $days jours',
      one: 'Ton essai se termine demain',
      zero: 'Ton essai se termine aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get trialNoticeManage => 'Gérer';

  @override
  String subjectsInTheMix(int n, int total) {
    return '$n sujets sur $total dans le mix';
  }

  @override
  String get mixLeaveOut => 'Le retirer';

  @override
  String get mixPutBack => 'Le remettre';

  @override
  String get lovesTitle => 'Choisis les trois que tu aimes';

  @override
  String get lovesLine => 'Tu peux les changer à tout moment dans Profil.';

  @override
  String lovesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sur 3',
      zero: 'Touches-en jusqu’à trois',
    );
    return '$_temp0';
  }

  @override
  String get skipsTitle => 'Des sujets à éviter ?';

  @override
  String skipsFull(int n) {
    return '$n au plus : touches-en un pour le remettre.';
  }

  @override
  String get lovesFull => 'Trois au plus : touches-en un pour le retirer.';

  @override
  String get lovesProfileTitle => 'Sujets que tu aimes';

  @override
  String get lovesProfileNone =>
      'Aucun pour l’instant. Choisis-en jusqu’à trois : ils reviendront plus souvent.';

  @override
  String get lovesEditLine =>
      'Jusqu’à trois. Ils reviennent plus souvent dans tes cinq.';

  @override
  String get next => 'Suivant';

  @override
  String get whatShouldWeTalkAbout => 'De quoi parle-t-on ?';

  @override
  String get fivePillsADayPick =>
      'Cinq cartes par jour, nouvelles chaque matin. Choisis les sujets que tu veux dans le mix — tu pourras les changer plus tard.';

  @override
  String startWithNTopics(int n) {
    return 'Commencer avec $n sujets';
  }

  @override
  String saveNTopics(int n) {
    return 'Enregistrer $n sujets';
  }

  @override
  String pickAtLeastN(int n) {
    return 'Choisis-en au moins $n';
  }

  @override
  String get swipeToSeeMore => 'Glisse pour voir la suite';

  @override
  String get introFiveTitle => 'Cinq cartes par jour';

  @override
  String get introFiveLine =>
      'Réponds, dis à quel point tu en es sûr, vois si tu avais raison.';

  @override
  String get introSureTitle => 'Indique ta certitude';

  @override
  String get introSureLine =>
      'Astute te montre combien de fois tu as raison à ce degré de certitude.';

  @override
  String get introSourceTitle => 'Chaque carte cite sa source';

  @override
  String get introSourceLine =>
      'Les cartes sont écrites avec l’IA. Voici comment on les vérifie.';

  @override
  String get tagline =>
      'Comprends le pourquoi des choses et jusqu\'où te fier à ce que tu sais';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get startReading => 'Commencer';

  @override
  String get haveAnAccount => 'Déjà un compte ?';

  @override
  String get signInLink => 'Se connecter';

  @override
  String get signInWelcomeTitle => 'Content de te revoir';

  @override
  String get signInWelcomeLine =>
      'Connecte-toi, et ta série, tes cartes gardées et ton historique reviennent avec toi.';

  @override
  String get keepStreakOnNewPhone => 'Garde ta série sur un nouveau téléphone';

  @override
  String get keepStreakTitle => 'Garde ta série';

  @override
  String get keepStreakLine =>
      'Connecte-toi, et un nouveau téléphone reprend là où celui-ci s’arrête : ta série, tes cartes gardées, ton historique.';

  @override
  String get signInNotNow => 'Pas maintenant';

  @override
  String subjectName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'thinking': 'Réflexion',
      'science': 'Sciences',
      'maths': 'Mathématiques',
      'space': 'Espace',
      'psychology': 'Psychologie',
      'economics': 'Économie',
      'technology': 'Technologie',
      'history': 'Histoire',
      'human_body': 'Corps humain',
      'philosophy': 'Philosophie',
      'pop_culture': 'Culture pop',
      'nature': 'Nature',
      'language': 'Langage',
      'weird_facts': 'Insolite',
      'sport': 'Sport',
      'cinema': 'Cinéma',
      'music': 'Musique',
      'art': 'Art',
      'medicine': 'Médecine',
      'food': 'Cuisine',
      'life': 'Vie',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get cardsInEnglishNote =>
      'Les cartes sont en anglais pour l’instant ; l’app parle ta langue.';

  @override
  String termsLine(String terms, String privacy) {
    return 'En continuant, tu acceptes nos $terms et notre $privacy';
  }

  @override
  String get termsLineTerms => 'Conditions d’utilisation';

  @override
  String get termsLinePrivacy => 'Politique de confidentialité';

  @override
  String get skip => 'Passer';

  @override
  String get barMoveCaps => 'À RETENIR';

  @override
  String get widgetFootPlain => 'Cinq cartes, deux minutes.';

  @override
  String widgetFootStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Série de $n jours',
      one: 'Série de $n jour',
    );
    return '$_temp0';
  }

  @override
  String get widgetFootDone => 'Terminé pour aujourd\'hui';

  @override
  String get widgetStreakStart => 'Lis les cinq du jour pour lancer une série.';

  @override
  String get widgetFiveTitle => 'Les cinq du jour';

  @override
  String widgetFiveRead(int n) {
    return '$n sur 5 lues';
  }

  @override
  String get widgetFiveDone => 'Les cinq sont lues';

  @override
  String get widgetFiveWaiting => 'Cinq nouvelles cartes t\'attendent';

  @override
  String get widgetShelfTitle => 'Explorer';

  @override
  String get widgetShelfFrom => 'Depuis Explorer';

  @override
  String get dayStreakCaps => 'JOURS DE SÉRIE';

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
    return 'Approfondir. Source : $source';
  }

  @override
  String get sourceKindPaper => 'Étude';

  @override
  String get sourceKindBook => 'Livre';

  @override
  String get sourceKindInstitution => 'Institution';

  @override
  String get sourceKindDocument => 'Document';

  @override
  String get sourceKindData => 'Données';

  @override
  String get sourceKindReference => 'Ouvrage de référence';

  @override
  String get sourceKindNews => 'Journal';

  @override
  String get sourceKindCompany => 'Source de l’entreprise';

  @override
  String get sourceKindStandard => 'Norme';

  @override
  String get sourceKindArithmetic => 'Calcul';

  @override
  String get plusIsActive => 'ASTUTE+ EST ACTIF';

  @override
  String tryFreeThen(int days, String price, String suffix) {
    return '$days jours gratuits, puis $price$suffix';
  }

  @override
  String subscribeFor(String price, String suffix) {
    return 'S\'abonner pour $price$suffix';
  }

  @override
  String get paywallRecordTitle => 'Découvre ce que tu sais vraiment.';

  @override
  String get paywallRecordMark => 'vraiment.';

  @override
  String get paywallRecordLine =>
      'Ta certitude face à tes bonnes réponses, semaine après semaine.';

  @override
  String paywallRecordOver(int sure, int right) {
    return 'Tu te dis sûr à $sure %. Tu as raison à $right %. Astute+ te montre si l’écart se réduit.';
  }

  @override
  String paywallRecordUnder(int sure, int right) {
    return 'Tu te dis sûr à $sure %. Tu as raison à $right % : tu en sais plus que tu ne crois.';
  }

  @override
  String paywallRecordEven(int sure, int right) {
    return 'Tu te dis sûr à $sure %. Tu as raison à $right % : presque pareil. Astute+ te montre si ça tient.';
  }

  @override
  String get paywallOutcomeTitle => 'Ne te fais avoir par personne.';

  @override
  String get paywallOutcomeMark => 'personne.';

  @override
  String get paywallOutcomeLine =>
      'Cinq choisies pour toi. Celles que tu rates reviennent.';

  @override
  String get paywallFiveTitle => 'Les cinq, à toi.';

  @override
  String get paywallFiveMark => 'à toi.';

  @override
  String get paywallReadTitle => 'Ce que tu as lu, jour après jour.';

  @override
  String get paywallReadMark => 'jour après jour.';

  @override
  String get paywallReadLine =>
      'Gratuitement, les sept derniers jours. Avec Astute+, tous.';

  @override
  String get perkGapTitle => 'L’écart, semaine après semaine';

  @override
  String get perkGapLine =>
      'Ton voyage, semaine après semaine : ta certitude face à tes réponses justes, et les coups que tu rates encore.';

  @override
  String get perkOwnFiveTitle => 'Les cinq, choisies pour toi';

  @override
  String get perkOwnFiveLine =>
      'Chaque jour, à ton niveau, et celles que tu rates reviennent.';

  @override
  String get perkReadTitle => 'Tous les jours que tu as lus';

  @override
  String get perkReadLine =>
      'Tes derniers jours, chacun avec ses cinq cartes, prêts à être rouverts.';

  @override
  String get perkAskTitle => 'Une IA t’explique chaque carte, en français';

  @override
  String get perkAskLine => 'Puis elle te teste sur un nouveau cas.';

  @override
  String get perkCoachTitle => 'Une note sur toi, chaque semaine';

  @override
  String get perkCoachLine =>
      'Tu la demandes, l’IA l’écrit : où tu te trompes, quoi travailler.';

  @override
  String get threeTitle => 'Les trois du jour';

  @override
  String threeStep(int n, int total) {
    return '$n sur $total';
  }

  @override
  String get threeSame =>
      'Les trois mêmes pour tout le monde aujourd\'hui. Une minute environ.';

  @override
  String threeYouSaid(String guess) {
    return 'Tu as dit $guess.';
  }

  @override
  String threePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n points',
      one: '+1 point',
      zero: 'Aucun point',
    );
    return '$_temp0';
  }

  @override
  String get threeNext => 'Suivant';

  @override
  String get threeSeeScore => 'Voir ton score';

  @override
  String get threeDone => 'Les trois du jour · terminé';

  @override
  String get threeYou => 'Toi';

  @override
  String whyMissing(String move) {
    return 'Un réflexe qui t\'échappe : $move';
  }

  @override
  String whyMoveAgain(String move) {
    return '$move, de retour dans un cas nouveau';
  }

  @override
  String get whyAgain => 'De retour pour un second regard';

  @override
  String whyGoal(String goal) {
    return 'Pour ton objectif : $goal';
  }

  @override
  String whyLiked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Comme $n cartes que tu as aimées',
      one: 'Comme une carte que tu as aimée',
    );
    return '$_temp0';
  }

  @override
  String whyHard(String subject) {
    return 'Une difficile : ton niveau en $subject est solide';
  }

  @override
  String whyLevel(String subject) {
    return 'À ton niveau en $subject';
  }

  @override
  String whyGentle(String subject) {
    return 'Une entrée en douceur : $subject';
  }

  @override
  String whyYourSubject(String subject) {
    return 'Tirée de $subject, un de tes sujets';
  }

  @override
  String get whyRandom => 'Tirée au hasard dans tes sujets';

  @override
  String get whyTitle => 'Pourquoi cette carte';

  @override
  String whyTrains(String move) {
    return 'Elle entraîne : $move';
  }

  @override
  String whyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Rencontré $n fois.',
      one: 'Rencontré une fois.',
    );
    return '$_temp0';
  }

  @override
  String whyRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Juste $n fois.',
      one: 'Juste une fois.',
      zero: 'Jamais juste encore.',
    );
    return '$_temp0';
  }

  @override
  String whyLevelRow(String subject) {
    return 'Ton niveau en $subject';
  }

  @override
  String whyLevelWord(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'starting': 'Au début',
      'some': 'En route',
      'strong': 'Solide',
      'other': 'En route',
    });
    return '$_temp0';
  }

  @override
  String get whyLastMetRow => 'Dernière fois avec ce réflexe';

  @override
  String whyDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il y a $n jours',
      one: 'Hier',
      zero: 'Aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get whyGoalRow => 'Ton objectif';

  @override
  String get whyLikedRow => 'Cartes semblables que tu as aimées';

  @override
  String get whyRandomLine =>
      'Avec l’offre gratuite, une partie de chaque jour est tirée au hasard dans les sujets que tu as gardés.';

  @override
  String get whyPlusLine =>
      'Avec Astute+, les cinq sont choisies pour toi : à ton niveau, selon tes goûts, et les réflexes qui t\'échappent reviennent.';

  @override
  String get whyMakeMine => 'Les cinq pour moi';

  @override
  String get whyMore => 'Plus comme ça';

  @override
  String get whyMoreDone => 'Noté : plus comme ça';

  @override
  String get whyLess => 'Moins';

  @override
  String get whyTune => 'Régler ton mélange';

  @override
  String get searchTry => 'Essaie';

  @override
  String get searchByNeed => 'Par besoin';

  @override
  String get searchByKind => 'Par type';

  @override
  String kindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'play': 'À jouer',
      'quiz': 'Quiz',
      'estimate': 'Estimations',
      'debate': 'Débats',
      'quick': 'Lectures rapides',
      'other': 'Cartes',
    });
    return '$_temp0';
  }

  @override
  String kindCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes',
      one: '$n carte',
    );
    return '$_temp0';
  }

  @override
  String get areaUsefulFor => 'Utile pour';

  @override
  String areaPaths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cours · dix cartes chacun',
      one: 'Un cours · dix cartes',
    );
    return '$_temp0';
  }

  @override
  String get areaMoves => 'Les réflexes que tu entraînes ici';

  @override
  String get areaMoreCards => 'Plus de cartes pour ça';

  @override
  String get pathKicker => 'Cours';

  @override
  String pathMeta(String subject, int n, int minutes) {
    return '$subject · $n cartes · environ $minutes min';
  }

  @override
  String pathPartOf(int part, int parts) {
    return 'Niveau $part sur $parts';
  }

  @override
  String pathTrains(String moves) {
    return 'Entraîne : $moves';
  }

  @override
  String pathReadOf(int n, int total) {
    return '$n sur $total lues';
  }

  @override
  String get pathFreeTag => 'Offerte';

  @override
  String get pathStart => 'Commencer le cours';

  @override
  String pathContinueAt(int n) {
    return 'Continuer · carte $n';
  }

  @override
  String get pathContinue => 'Continuer';

  @override
  String get notesTitle => 'Notes';

  @override
  String get noteYours => 'Ta note';

  @override
  String get noteAdd => 'Ajouter une note';

  @override
  String get noteEdit => 'Modifier';

  @override
  String get noteSave => 'Enregistrer';

  @override
  String get noteDelete => 'Supprimer la note';

  @override
  String get noteHint => 'Que veux-tu retenir de cette carte ?';

  @override
  String get notesEmpty =>
      'Pas encore de notes. Ouvre une carte que tu as gardée et écris ce que tu veux retenir.';

  @override
  String get pathUnlock => 'Débloquer tous les cours';

  @override
  String get pathFreeLine =>
      'Les deux premières cartes de chaque cours sont offertes.';

  @override
  String pathNextPart(int n) {
    return 'Niveau $n : aller plus loin';
  }

  @override
  String pathDeeperLine(int n) {
    return '$n cartes de plus sur le même thème, plus difficiles.';
  }

  @override
  String get pathAgain => 'Le relire';

  @override
  String get subjectKicker => 'Sujet';

  @override
  String subjectReadOf(int n, int total) {
    return '$n cartes lues sur $total';
  }

  @override
  String subjectRight(int right, int answered) {
    return '$right justes sur $answered réponses';
  }

  @override
  String subjectToNext(int n, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n bonnes réponses avant le niveau $level',
      one: 'Une bonne réponse avant le niveau $level',
    );
    return '$_temp0';
  }

  @override
  String get subjectLevel => 'Niveau';

  @override
  String subjectInside(String subject) {
    return 'Dans $subject';
  }

  @override
  String get journeySubjectsTap => 'Touche un sujet pour voir sa page.';

  @override
  String moveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Taux de base',
      'survivorship': 'Survivants',
      'regression': 'Retour à la moyenne',
      'confirmation': 'Confirmation',
      'anchoring': 'Ancrage',
      'sampling': 'Échantillon',
      'confounding': 'Facteurs cachés',
      'counterfactual': 'Comparé à quoi',
      'multipleComparisons': 'Essais multiples',
      'availability': 'Disponibilité',
      'sunkCost': 'Coûts irrécupérables',
      'conjunction': 'Conjonction',
      'conditional': 'Probabilité conditionnelle',
      'independence': 'Indépendance',
      'coincidence': 'Coïncidences',
      'exponential': 'Croissance exponentielle',
      'reflection': 'La réponse rapide',
      'simpson': 'Agrégats',
      'estimation': 'Estimation',
      'computation': 'Faire le calcul',
      'other': 'Raisonnement',
    });
    return '$_temp0';
  }

  @override
  String moveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'La précision d\'un test n\'est pas la probabilité que ça te concerne',
      'survivorship': 'Les données que tu as sont celles qui ont survécu',
      'regression': 'Les extrêmes reviennent d\'eux-mêmes',
      'confirmation': 'Chercher un oui n\'est pas un test',
      'anchoring': 'Le premier chiffre dit déplace tous les suivants',
      'sampling': 'Qui entre dans l\'échantillon décide de ce qu\'il peut dire',
      'confounding': 'Autre chose cause peut-être les deux',
      'counterfactual': 'Un changement ne dit rien sans point de comparaison',
      'multipleComparisons': 'Teste assez de choses et l\'une passera',
      'availability': 'Facile à imaginer ne veut pas dire fréquent',
      'sunkCost': 'Dépensé, c\'est dépensé : seul ce qui reste se décide',
      'conjunction':
          'Les détails rendent une histoire plus crédible et moins probable',
      'conditional': 'Ce qu\'on t\'a dit change les chances',
      'independence': 'Le hasard n\'a pas de mémoire',
      'coincidence':
          'Les choses rares sont fréquentes quand on essaie beaucoup',
      'exponential': 'Personne n\'a d\'intuition pour les doublements',
      'reflection': 'La réponse qui vient en premier est celle à vérifier',
      'simpson': 'Un tout peut pencher là où aucune partie ne penche',
      'estimation': 'Découpe l\'impossible en choses que tu peux estimer',
      'computation': 'Un problème que tu peux vraiment finir',
      'other': 'Raisonnement',
    });
    return '$_temp0';
  }

  @override
  String get threeSend => 'L\'envoyer';

  @override
  String get threeWhy => 'Voir le pourquoi';

  @override
  String threeYesterday(int score) {
    return 'Les trois d\'hier : $score sur 300.';
  }

  @override
  String get fiveTitle => 'Le défi du jour';

  @override
  String get fiveSame =>
      'Les cinq mêmes pour tout le monde aujourd\'hui. Deux minutes environ.';

  @override
  String get fiveDone => 'Le défi du jour · relevé';

  @override
  String dailyOf(int max) {
    return 'sur $max';
  }

  @override
  String dailyPickRight(String answer) {
    return 'Juste : $answer';
  }

  @override
  String dailyPickWrong(String answer) {
    return 'Pas tout à fait. Juste : $answer';
  }

  @override
  String dailyYourPick(String answer) {
    return 'La tienne : $answer';
  }

  @override
  String dailyBetter(int pct, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mieux que $pct % des $n joueurs du jour.',
    );
    return '$_temp0';
  }

  @override
  String dailyPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Pour l\'instant, $n joueurs aujourd\'hui.',
      one: 'Pour l\'instant, $n joueur aujourd\'hui.',
    );
    return '$_temp0';
  }

  @override
  String dailyFirst(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Parmi les $n premiers à jouer aujourd\'hui : encore trop peu de joueurs pour comparer.',
      one: 'Le premier à jouer aujourd\'hui : encore trop peu de joueurs pour comparer.',
    );
    return '$_temp0';
  }

  @override
  String get dailyCounting => 'Décompte des joueurs du jour…';

  @override
  String dailyAverage(int right, int total, String avg) {
    return 'Tu en as trouvé $right sur $total. Sur celles-ci, les lecteurs en trouvent $avg en moyenne.';
  }

  @override
  String get dailyUncounted =>
      'Impossible de compter les joueurs du jour pour l\'instant.';

  @override
  String get dailyEach => 'Question par question';

  @override
  String dailyItemRight(int pct) {
    return '$pct % des joueurs du jour ont trouvé';
  }

  @override
  String dailyItemGuess(String guess) {
    return 'Estimation moyenne du jour : $guess';
  }

  @override
  String get dailyItemFew => 'Encore trop peu de réponses pour comparer';

  @override
  String fiveYesterday(int score) {
    return 'Les cinq d\'hier : $score sur 500.';
  }

  @override
  String fiveShareHead(String date) {
    return 'Astute · Le défi du jour · $date';
  }

  @override
  String fiveChallengeLine(int right) {
    return 'Aux cinq du jour sur Astute, j\'ai eu $right sur 5. Tu fais mieux ?';
  }

  @override
  String get fiveChallengeAll =>
      'Aux cinq du jour sur Astute, j\'ai eu 5 sur 5. Tu fais aussi bien ?';

  @override
  String get fiveChallengeInvite =>
      'Le défi du jour sur Astute. Tu en auras combien ?';

  @override
  String threeShareHeadIn(String subject, String date) {
    return 'Astute · Les trois du jour · $subject · $date';
  }

  @override
  String dailyShareScore(int score, int max, int day) {
    return '$score sur $max · jour $day';
  }

  @override
  String dailyShareScoreAlone(int score, int max) {
    return '$score sur $max';
  }

  @override
  String get skillsTitle => 'Quoi apprendre';

  @override
  String get skillsTitleMark => 'apprendre';

  @override
  String get skillsLine =>
      'Chaque réponse fait bouger ton score. Celles qui entraînent ce que tu choisis portent sa marque.';

  @override
  String get skillsDone => 'Terminé';

  @override
  String get skillsFocus => 'PRIORITÉ';

  @override
  String get skillMarkKicker => 'CETTE CARTE ENTRAÎNE';

  @override
  String skillMarkLabel(String skill) {
    return 'Entraîne $skill';
  }

  @override
  String get skillMarkBody =>
      'Une des compétences que tu as mises en avant. Chaque réponse sur une carte comme celle-ci fait bouger ton score.';

  @override
  String get skillMarkOpen => 'Voir cette compétence';

  @override
  String get trainingTitle => 'Ton entraînement';

  @override
  String get trainingLine =>
      'Chaque réponse fait bouger ton score, surtout une carte difficile réussie. Il n’y a pas de plafond.';

  @override
  String get trainingOthers => 'Les autres';

  @override
  String get trainingEmpty =>
      'Choisis ce que tu veux améliorer. Chaque réponse sur une carte qui l’entraîne fait bouger ton score, et la carte porte sa marque.';

  @override
  String get trainingPick => 'Choisir des compétences';

  @override
  String trainingMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'et $n autres',
      one: 'et $n autre',
    );
    return '$_temp0';
  }

  @override
  String get aimTitle => 'Où veux-tu y voir plus clair ?';

  @override
  String get aimLine =>
      'Choisis-en un. Chaque jour, des cartes pour ça, et tu peux le changer quand tu veux.';

  @override
  String aimWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes pour ça cette semaine',
      one: '1 carte pour ça cette semaine',
      zero: 'Aucune carte pour ça cette semaine',
    );
    return '$_temp0';
  }

  @override
  String answersRightOf(int right, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right justes sur $n',
      one: '1 juste sur $n',
    );
    return '$_temp0';
  }

  @override
  String get aimOpen => 'Tout pour cet objectif';

  @override
  String get aimPlus =>
      'Avec Astute+ : tous ses cours, et chaque semaine une note sur tes erreurs.';

  @override
  String get aimNone =>
      'Choisis où tu veux y voir plus clair : chaque jour, des cartes pour ça.';

  @override
  String get aimPick => 'Choisir un objectif';

  @override
  String get strengthsTitle => 'Tes points forts';

  @override
  String get strengthsLine =>
      'Tiré de tes réponses, pas d’un choix : là où tu as le plus juste, et là où tu te trompes.';

  @override
  String strengthsFew(String skills) {
    return 'Encore trop peu de réponses : $skills.';
  }

  @override
  String strengthsPractice(String skill) {
    return 'S’entraîner : $skill';
  }

  @override
  String get strengthsBest => 'Ton point fort';

  @override
  String get strengthsWeak => 'Là où tu te trompes le plus';

  @override
  String get strengthsLocked =>
      'Là où tu te trompes le plus, et le reste, avec Astute+.';

  @override
  String get strengthsEmpty =>
      'Encore quelques réponses, et tu verras ici tes points forts.';

  @override
  String get readTitle => 'Là où tu y vois déjà clair';

  @override
  String get readBlind => 'Ton angle mort';

  @override
  String get readLocked =>
      'Cinq cartes sur ton angle mort, et ton profil entier, avec Astute+.';

  @override
  String get readEmpty =>
      'Encore quelques réponses, et tu verras ici où tu y vois clair et où non.';

  @override
  String get readNoAim =>
      'Choisis ci-dessus où tu veux y voir plus clair : tes réponses te diront où c’est déjà le cas.';

  @override
  String get readLine =>
      'Les compétences que demande cet objectif, lues dans tes réponses : là où tu y vois clair, et ton angle mort.';

  @override
  String get readOthers => 'Le reste de ton profil';

  @override
  String get focusTitle => 'La priorité de la semaine';

  @override
  String get focusFromGoal =>
      'Choisie d’après ton objectif : chaque semaine une compétence différente.';

  @override
  String get focusFromMisses =>
      'Choisie d’après tes réponses : là où tu te trompes le plus.';

  @override
  String get focusLine =>
      'Les cartes qui l’entraînent portent sa marque. Dimanche, le bilan de la semaine.';

  @override
  String focusLast(String skill) {
    return 'La semaine dernière : $skill';
  }

  @override
  String focusNext(String skill) {
    return 'Dès lundi : $skill';
  }

  @override
  String get focusResult => 'Le bilan de la semaine';

  @override
  String get focusPlus =>
      'Avec Astute+, ce sont tes réponses qui choisissent la priorité : là où tu te trompes le plus.';

  @override
  String get focusMarkBody =>
      'Cette semaine, tu entraînes cette compétence : les cartes qui l’entraînent portent cette marque. Dimanche, tu verras le bilan.';

  @override
  String focusShelf(String skill) {
    return 'Priorité de la semaine : $skill';
  }

  @override
  String get focusShelfLine => 'Des cartes qui l’entraînent, pas encore lues.';

  @override
  String get focusOpen => 'Ta semaine';

  @override
  String get scoreTitle => 'Score Astute';

  @override
  String scoreWeek(String n) {
    return '$n cette semaine';
  }

  @override
  String get scoreStart => 'Ta première réponse le lance.';

  @override
  String scoreMoveLabel(String name, String n) {
    return '$name : $n pour cette réponse';
  }

  @override
  String scoreAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'sur $n réponses',
      one: 'sur $n réponse',
    );
    return '$_temp0';
  }

  @override
  String get videoKicker => 'Vidéo';

  @override
  String get videoPlay => 'Lire';

  @override
  String get videoPause => 'Pause';

  @override
  String get videoWatchAgain => 'Revoir';

  @override
  String get videoOffline =>
      'La vidéo a besoin d’une connexion. Touche pour réessayer.';

  @override
  String get skillsRowTitle => 'Ce que tu veux apprendre';

  @override
  String skillName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Esprit critique',
      'decisions': 'Mieux décider',
      'money': 'Argent et épargne',
      'numbers': 'Chiffres et statistiques',
      'talk': 'Communiquer',
      'persuade': 'Persuader',
      'people': 'Comprendre les gens',
      'fakes': 'Repérer les intox',
      'science': 'Penser en scientifique',
      'focus': 'Concentration',
      'lead': 'Leadership',
      'culture': 'Culture générale',
      'other': '$key',
    });
    return '$_temp0';
  }

  @override
  String skillLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Distinguer un bon argument d’un argument trompeur.',
      'decisions':
          'Choisir avec les risques et les probabilités, pas à l’instinct.',
      'money': 'Prix, intérêts, offres : où va ton argent.',
      'numbers': 'Lire pourcentages et graphiques sans se faire avoir.',
      'talk': 'Te faire comprendre, à l’oral comme à l’écrit.',
      'persuade': 'Convaincre, et voir quand on cherche à te convaincre.',
      'people': 'Pourquoi les gens font ce qu’ils font.',
      'fakes': 'Repérer fausses nouvelles, photos truquées et études gonflées.',
      'science': 'Mettre une idée à l’épreuve avant d’y croire.',
      'focus': 'Garder ton attention là où elle compte, plus longtemps.',
      'lead': 'Mener un groupe et décider pour tous.',
      'culture': 'Histoire, sciences, art : ce que tout le monde cite.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get perkFiveShort =>
      'À ton niveau, et celles que tu rates reviennent.';

  @override
  String get perkShelvesTitle => 'Des livres en 15 minutes, et tous les cours';

  @override
  String get perkShelvesLine => 'Tous ouverts. Les livres s’écoutent aussi.';

  @override
  String get perkGapShort => 'Ta certitude face à tes bonnes réponses.';

  @override
  String get perkReadShort => 'À rouvrir quand tu veux.';

  @override
  String get trialToday => 'Aujourd\'hui · tout Astute+, gratuit';

  @override
  String trialReminder(int day) {
    return 'Jour $day · on te le rappelle';
  }

  @override
  String trialCharge(int day, String price, String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'year': 'par an',
      'other': 'par mois',
    });
    return 'Jour $day · $price $_temp0, renouvelé automatiquement jusqu’à résiliation';
  }

  @override
  String chargedTodayRenews(String price, String suffix) {
    return '$price$suffix prélevés aujourd’hui, renouvelés automatiquement jusqu’à résiliation';
  }

  @override
  String renewsAfterFree(int days, String price, String suffix) {
    return '$days jours gratuits, puis $price$suffix, renouvelés automatiquement jusqu’à résiliation';
  }

  @override
  String cancelHow(String where) {
    return 'Résilie à tout moment dans $where, au moins 24 heures avant le renouvellement.';
  }

  @override
  String get cancelWhereIos => 'Réglages › ton nom › Abonnements';

  @override
  String get cancelWhereAndroid =>
      'Google Play › Paiements et abonnements › Abonnements';

  @override
  String storeAsking(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'On demande les prix à l’App Store…',
      'other': 'On demande les prix à Google Play…',
    });
    return '$_temp0';
  }

  @override
  String storeUnreachable(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Impossible de joindre l’App Store',
      'other': 'Impossible de joindre Google Play',
    });
    return '$_temp0';
  }

  @override
  String get storeUnreachableLine =>
      'Les prix et l’essai gratuit viennent du store. Vérifie ta connexion et réessaie.';

  @override
  String get tryAgain => 'Réessayer';

  @override
  String get purchasePending =>
      'En attente d’approbation. Astute+ s’ouvrira dès que le paiement sera passé.';

  @override
  String get oneMoment => 'Un instant…';

  @override
  String get purchaseConfirming => 'Confirmation du paiement…';

  @override
  String get purchaseConfirmingSlow =>
      'C’est plus long que d’habitude. Le paiement est en sécurité : Astute+ s’activera tout seul.';

  @override
  String get closeLabel => 'Fermer';

  @override
  String get thatDidNotGoThrough => 'Ça n\'est pas passé.';

  @override
  String get plusIsBack => 'Astute+ est de retour.';

  @override
  String get nothingToRestore => 'Rien à restaurer sur ce compte.';

  @override
  String get planYearly => 'Annuel';

  @override
  String get planMonthly => 'Mensuel';

  @override
  String get perYearShort => '/an';

  @override
  String get perMonthShort => '/mois';

  @override
  String get perYear => 'par an';

  @override
  String aMonth(String price) {
    return '$price par mois';
  }

  @override
  String savePercent(int n) {
    return 'ÉCONOMISE $n %';
  }

  @override
  String get perMonth => 'par mois';

  @override
  String get billedMonthly => 'facturé chaque mois';

  @override
  String get cancelTheTrial => 'Annuler l\'essai';

  @override
  String get cancelAnyTime => 'Annule quand tu veux';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get termsOfUse => 'Conditions';

  @override
  String get privacyPolicy => 'Confidentialité';

  @override
  String planPrice(String label, String price, String per) {
    return '$label, $price $per';
  }

  @override
  String get pickASideNoRightAnswer =>
      'Choisis un camp. Il n\'y a pas de bonne réponse.';

  @override
  String get estimateCloseEnough => 'Estime. Être proche compte.';

  @override
  String get tapToReveal => 'Touche pour révéler';

  @override
  String get verdictRight => 'Juste.';

  @override
  String get verdictClose => 'Assez proche.';

  @override
  String get verdictWrong => 'Pas tout à fait.';

  @override
  String verdictSure(int pct) {
    return 'Tu étais sûr à $pct %.';
  }

  @override
  String verdictYouSaid(String given) {
    return 'Tu as dit $given';
  }

  @override
  String verdictYouSaidSure(String given, int pct) {
    return 'Tu as dit $given, sûr à $pct %';
  }

  @override
  String verdictRightIs(String answer) {
    return 'Juste : $answer';
  }

  @override
  String verdictRightWithin(String answer, String low, String high) {
    return 'Juste : $answer (de $low à $high, ça comptait)';
  }

  @override
  String get giveMeANudge => 'Donne-moi un indice';

  @override
  String get beingRightMattersLess =>
      'Avoir raison compte moins que savoir à quelle fréquence tu l\'as.';

  @override
  String get writeItBeforeTheirs => 'Écris-le avant de lire le leur.';

  @override
  String get youAnsweredThisOne => 'Tu as déjà répondu à celle-ci.';

  @override
  String get reviewGotIt => 'Bien vu';

  @override
  String get reviewNotThisTime => 'Pas cette fois';

  @override
  String get reviewSkipped => 'Tu as passé celle-ci';

  @override
  String get reviewYourSide => 'Ton camp';

  @override
  String get reviewYourAnswer => 'Ta réponse';

  @override
  String get reviewTapForWhy => 'Touche une réponse pour voir pourquoi.';

  @override
  String reviewYouSaid(String answer) {
    return 'Ta réponse : $answer';
  }

  @override
  String difficultyLabel(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'easy': 'Facile',
      'medium': 'Moyen',
      'hard': 'Difficile',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String commitBeforeYouTurn(String difficulty) {
    return '$difficulty · engage-toi avant de la retourner.';
  }

  @override
  String get yourAnswer => 'Ta réponse';

  @override
  String get checkMyAnswer => 'Vérifier ma réponse';

  @override
  String get howSureAreYou => 'À quel point es-tu sûr ?';

  @override
  String percentSure(int n) {
    return '$n pour cent sûr';
  }

  @override
  String get inOneLineWhy => 'En une ligne — pourquoi ?';

  @override
  String get because => 'Parce que…';

  @override
  String get nowShowMeTheOtherSide => 'Montre-moi l\'autre côté';

  @override
  String get skipShowMeAnyway => 'Passer — montre quand même';

  @override
  String get youTookCaps => 'TU AS PRIS';

  @override
  String get putSimplyCaps => 'EN CLAIR';

  @override
  String get explainLikeImThree => 'Explique-le comme à un enfant';

  @override
  String get whatTheOtherSideSaysCaps => 'CE QUE DIT L\'AUTRE CÔTÉ';

  @override
  String get whatTheOtherSideSays => 'Ce que dit l\'autre côté';

  @override
  String theTrap(String trap) {
    return 'Le piège : $trap';
  }

  @override
  String youTookTheSide(String side) {
    return 'Tu as pris le camp : $side';
  }

  @override
  String atPercentSure(int n) {
    return ' à $n % de certitude';
  }

  @override
  String youGotThisOne(String sure) {
    return 'Tu as eu celle-ci$sure';
  }

  @override
  String youSaidAnswer(String answer, String sure) {
    return 'Tu as dit $answer$sure';
  }

  @override
  String get swipeForTheNextOne => 'Glisse pour la suivante';

  @override
  String get musicSound => 'Son des cartes de musique';

  @override
  String get musicSoundIsOff => 'Le son des cartes de musique est coupé.';

  @override
  String get musicSoundTurnOn => 'Activer';

  @override
  String get thatWasTheOnlyOne => 'C\'était la seule';

  @override
  String get lastOne => 'La dernière';

  @override
  String deckEndTitle(String word) {
    return 'Voilà les $word.';
  }

  @override
  String get deckEndAgain => 'Recommencer depuis la première';

  @override
  String indexOfN(int i, int n) {
    return '$i/$n';
  }

  @override
  String get couldNotRenderCard => 'Impossible de dessiner la carte.';

  @override
  String get textCopiedInstead => 'Le texte a été copié à la place.';

  @override
  String get copiedToClipboard => 'Copié dans le presse-papiers.';

  @override
  String get rendering => 'Rendu en cours…';

  @override
  String get theSourceGoesWithIt => 'La source part avec';

  @override
  String get shareMyDay => 'Partager';

  @override
  String climbedTo(String rung) {
    return 'Aujourd\'hui t\'a fait monter à $rung';
  }

  @override
  String rightOfAsked(int right, int asked) {
    return '$right sur $asked justes';
  }

  @override
  String saidSure(int sure) {
    return 'sûr à $sure %';
  }

  @override
  String cardsCameBack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n cartes auxquelles tu as répondu il y a quelques jours, revenues pour voir si c\'est resté',
      one: 'Une carte à laquelle tu as répondu il y a quelques jours, revenue pour voir si c\'est resté',
    );
    return '$_temp0';
  }

  @override
  String get cameBack => 'Tu t\'en souviens encore ?';

  @override
  String get holdACardYouLike => 'Tu aimes ? Maintiens';

  @override
  String likedToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n aimées aujourd\'hui',
      one: '$n aimée aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get liked => 'Aimées';

  @override
  String likedN(int n) {
    return 'Aimées · $n';
  }

  @override
  String get nothingLikedYet => 'Rien d\'aimé pour l\'instant';

  @override
  String get likeThisPill => 'J\'aime cette carte';

  @override
  String get removeFromLiked => 'Retirer des aimées';

  @override
  String get removedFromLiked => 'Retirée des aimées.';

  @override
  String get lessLikeThis => 'Moins comme ça';

  @override
  String get whatYouLikedLandsHere => 'Celles que tu relirais';

  @override
  String get holdToLikeLandsHere =>
      'Maintiens une carte que tu aimes et elle atterrit ici — et l\'app t\'en donne d\'autres du même genre.';

  @override
  String get tapTheBookmarkLandsHere =>
      'Touche le marque-page d\'une carte et elle atterrit ici — celles qui ont changé ta façon de penser, gardées.';

  @override
  String get nudgeTitle => 'Tes cinq sont prêtes';

  @override
  String get nudgeEveningTitle => 'Il reste du temps pour tes cinq';

  @override
  String get nudgeBookTitle => 'Gratuit cette semaine';

  @override
  String nudgeBookBody(String title, String author, int minutes) {
    return '$title, de $author : les grandes idées en $minutes minutes.';
  }

  @override
  String get nudgeFreezeTitle => 'Ta série est protégée';

  @override
  String nudgeFreezeBody(String question) {
    return 'Hier, ton joker t\'a couvert. Aujourd\'hui : $question';
  }

  @override
  String get nudgeSureTitle => 'De celle-ci tu étais sûr';

  @override
  String nudgeSureBody(String question, int sure) {
    return '$question — tu avais dit $sure %.';
  }

  @override
  String nudgeTwoWeeksTitle(int read) {
    return 'Il y a deux semaines tu avais lu $read cartes';
  }

  @override
  String nudgeTwoWeeksBody(int gap, String question) {
    return 'Ta confiance était à $gap points de la réalité. Aujourd\'hui : $question';
  }

  @override
  String nudgeTwoWeeksBodyNoGap(int answered, String question) {
    return '$answered réponses jusqu\'ici. Aujourd\'hui : $question';
  }

  @override
  String get yourJourney => 'Ton voyage';

  @override
  String journeySince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Depuis ta dernière visite, il y a $days jours',
      one: 'Depuis ta dernière visite, hier',
      zero: 'Depuis ta dernière visite, plus tôt aujourd’hui',
    );
    return '$_temp0';
  }

  @override
  String journeySinceMark(String n) {
    return '$n depuis ta dernière visite';
  }

  @override
  String get thePath => 'Le chemin';

  @override
  String get youAreHere => 'TU ES ICI';

  @override
  String reachedOn(String date) {
    return 'Atteint le $date';
  }

  @override
  String readSoFar(int n, int of) {
    return '$n sur $of lues pour l\'instant';
  }

  @override
  String nRead(int n) {
    return '$n lues';
  }

  @override
  String get topLevel => 'Niveau max';

  @override
  String plusNToday(int n) {
    return '+$n aujourd\'hui';
  }

  @override
  String get bySubject => 'Par sujet';

  @override
  String get pts => 'points';

  @override
  String nStillWithYou(int n) {
    return '$n encore avec toi';
  }

  @override
  String nMoves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pièges',
      one: '$n piège',
    );
    return '$_temp0';
  }

  @override
  String get scoreStartsToday =>
      'Ton score commence avec les cinq d\'aujourd\'hui.';

  @override
  String get anonymousUsage => 'Données d’usage';

  @override
  String get anonymousUsageLine =>
      'Comment l’app est utilisée — ce qui est lu, gardé et dit, et ce qui ne marche pas — pour que les prochaines cartes soient meilleures. Jamais ton nom, ton e-mail ni ce que tu écris.';

  @override
  String get usageOn => 'Partagées, sans ton nom ni tes mots.';

  @override
  String get usageOff => 'Plus rien n’est mesuré.';

  @override
  String get consentTitle => 'Tu nous aides à améliorer Astute ?';

  @override
  String get consentLine =>
      'Partage ta façon d’utiliser l’app — jamais ton nom, ton e-mail ni ce que tu écris.';

  @override
  String get consentCardLine =>
      'Nous comptons comment l’app est utilisée, sans publicité et jamais avec ton nom.';

  @override
  String get consentNo => 'Non, merci';

  @override
  String get consentYes => 'Oui, partager';

  @override
  String consentChangeLater(String profile, String setting) {
    return 'Tu peux changer d’avis à tout moment dans $profile, sous $setting.';
  }

  @override
  String get genresTitle => 'Quelles parties ?';

  @override
  String get genresLine =>
      'Touche un genre pour le passer. Maintiens-le et les sujets plus précis qu’il contient s’ouvrent juste dessous.';

  @override
  String get partsOfferLine =>
      'Après quelques jours, tu connais les cartes. Dans chaque sujet, garde les parties qui t’intéressent et laisse le reste.';

  @override
  String get partsOfferRow =>
      'Choisis les parties de chaque sujet qui te plaisent';

  @override
  String get partsOfferChoose => 'Choisir les parties';

  @override
  String get partsOfferNotNow => 'Pas maintenant';

  @override
  String get insideGenre => 'Dedans';

  @override
  String nOfSixOn(int n, int total) {
    return '$n sur $total actifs';
  }

  @override
  String get offInYourMix => 'hors de ton mélange';

  @override
  String continueGenresOn(int on, int total) {
    return 'Continuer · $on genres sur $total actifs';
  }

  @override
  String get mixRarely => 'Rarement';

  @override
  String get mixSometimes => 'Parfois';

  @override
  String get mixOften => 'Souvent';

  @override
  String get mixALot => 'Beaucoup';

  @override
  String get mixFull => 'À fond';

  @override
  String get forYouChip => 'POUR TOI';

  @override
  String get againChip => 'ENCORE';

  @override
  String get magicLine =>
      'Cinq cartes par jour choisies pour toi : de ton mix, à ton niveau, et celles que tu rates reviennent. Dès demain.';

  @override
  String get plusCardHeadline => 'Les cinq, à toi.';

  @override
  String get plusCardLine =>
      'Cinq cartes par jour de ton mix, à ton niveau. Ton voyage. Toute ton archive.';

  @override
  String get archiveBeforeThisWeek => 'Avant cette semaine';

  @override
  String get weekKeptThreeOwn =>
      'Sept jours d\'affilée : demain, trois des cinq sont à toi.';

  @override
  String get weekKeptSundayFourOwn =>
      'Sept jours d\'affilée, et demain c\'est dimanche : quatre des cinq sont à toi.';

  @override
  String get topOfTheWeek => 'Top de la semaine';

  @override
  String get topOfTheMonth => 'Top du mois';

  @override
  String topIn(String subject) {
    return 'Top en $subject';
  }

  @override
  String get topLineWeek =>
      'Les plus aimées, gardées et racontées ces 7 derniers jours';

  @override
  String get topLineMonth =>
      'Les plus aimées, gardées et racontées ces 30 derniers jours';

  @override
  String get topWeek => 'Semaine';

  @override
  String get topMonth => 'Mois';

  @override
  String topReaders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lecteurs',
      one: '$n lecteur',
    );
    return '$_temp0';
  }

  @override
  String get topPicksTitle => 'La sélection d’Astute';

  @override
  String get topPicksLine => 'De bonnes cartes pour commencer.';

  @override
  String get readMark => 'Lue';

  @override
  String get lovedSinceTheStart => 'Les plus aimées depuis le début';

  @override
  String lovedIn(String subject) {
    return 'Les plus aimées en $subject';
  }

  @override
  String get lovedLine =>
      'Ce que les lecteurs ont le plus gardé, et que tu n\'as pas encore lu';

  @override
  String get forYouShelf => 'Pour toi';

  @override
  String get forYouLine => 'Ce que ta lecture met en premier';

  @override
  String get cardComing => 'Chargement';

  @override
  String get cardNoSignal => 'Pas de connexion';

  @override
  String get cardNoSignalLine =>
      'Elle s\'affiche dès que tu es de nouveau en ligne.';

  @override
  String get exploreOffline =>
      'Tu es hors ligne. Voici Explorer tel qu\'il a été lu la dernière fois.';

  @override
  String get askYourselfCaps => 'DEMANDE-TOI';

  @override
  String get themeMyths => 'Mythes démontés';

  @override
  String get themeMythsLine =>
      'Ce que presque tout le monde croit, et pourquoi c\'est faux';

  @override
  String get themeParadoxes => 'Paradoxes';

  @override
  String get themeParadoxesLine =>
      'Deux choses vraies qui ne devraient pas l\'être ensemble';

  @override
  String get themeNumbers => 'Des chiffres qui surprennent';

  @override
  String get themeNumbersLine => 'Là où le chiffre est le coup de théâtre';

  @override
  String get themePractical => 'À utiliser aujourd\'hui';

  @override
  String get themePracticalLine =>
      'Quelque chose à essayer, ou à glisser dans une conversation, avant ce soir';

  @override
  String get themeOrigins => 'D\'où ça vient';

  @override
  String get themeOriginsLine =>
      'L\'origine de choses que tu utilises chaque jour';

  @override
  String get themeStories => 'Histoires vraies';

  @override
  String get themeStoriesLine => 'Des choses vraiment arrivées';

  @override
  String get storyHint =>
      'Touche pour continuer · maintiens pour mettre en pause';

  @override
  String get storyTapOn => 'Touche pour continuer';

  @override
  String get storyPrevious => 'Précédent';

  @override
  String get storyClose => 'Fermer l\'histoire';

  @override
  String get storySave => 'Garder';

  @override
  String get storySaved => 'Gardée';

  @override
  String get storyShare => 'Partager';

  @override
  String get storyOpenCard => 'Ouvrir la carte';

  @override
  String get themeDebates => 'Choisis ton camp';

  @override
  String get themeDebatesLine =>
      'Pas de bonne réponse, seulement un meilleur argument';

  @override
  String get themeWorkItOut => 'Fais le calcul';

  @override
  String get themeWorkItOutLine =>
      'Devine le nombre avant que la carte te le dise';

  @override
  String get themeSeen => 'À voir';

  @override
  String get themeSeenLine => 'Des cartes qui dessinent leur idée';

  @override
  String get themeSharpest => 'Pour les plus vifs';

  @override
  String get themeSharpestLine => 'Les cartes les plus difficiles';

  @override
  String get themePast0 => 'Le monde antique';

  @override
  String get themePast1 => 'Du XVIIe au XIXe siècle';

  @override
  String get themePast2 => 'Le siècle dernier';

  @override
  String get themePastLine => 'Une autre époque à chaque retour';

  @override
  String get themePlace0 => 'Asie et Moyen-Orient';

  @override
  String get themePlace1 => 'Les Amériques';

  @override
  String get themePlace2 => 'L\'Europe';

  @override
  String get themePlaceLine => 'Une autre région du monde à chaque retour';

  @override
  String get themeTrueOrFalse => 'Vrai ou faux ?';

  @override
  String get themeTrueOrFalseLine =>
      'Décide avant de retourner. Presque tout le monde se trompe';

  @override
  String get themeReasoning => 'Juste raisonner';

  @override
  String get themeReasoningLine =>
      'Rien à retenir : seulement une façon d\'y réfléchir';

  @override
  String get themeIdeas => 'Grandes idées';

  @override
  String get themeIdeasLine =>
      'La théorie derrière les choses, une idée à la fois';

  @override
  String get themeCurious => 'Juste curieux';

  @override
  String get themeCuriousLine => 'Pour le plaisir de savoir pourquoi';

  @override
  String get themeMoving => 'En mouvement';

  @override
  String get themeMovingLine =>
      'Ce qui change en ce moment, et pourquoi ça compte';

  @override
  String get themeHowItWorks => 'Comment ça marche vraiment';

  @override
  String get themeHowItWorksLine =>
      'Le mécanisme derrière ce que tu vois chaque jour';

  @override
  String get themePuzzles => 'Casse-têtes';

  @override
  String get themePuzzlesLine => 'Des énigmes pour un stylo et une minute';

  @override
  String weekRecapMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de plus de ta semaine avec Astute+',
      one: '$n de plus de ta semaine avec Astute+',
    );
    return '$_temp0';
  }

  @override
  String get weekReviewTitle => 'Révise la semaine';

  @override
  String get weekReviewLine =>
      'Les questions de tes cartes de la semaine. Réponds-y encore : c\'est comme ça qu\'elles restent.';

  @override
  String get weekReviewGo => 'Réviser';

  @override
  String get weekReviewNone =>
      'Les cartes que tu lis cette semaine reviennent ici, à réviser.';

  @override
  String get plusInTheApp =>
      'Astute+ est dans l\'app : télécharge Astute sur iPhone ou Android pour commencer ton essai gratuit.';

  @override
  String get purchaseComplete => 'Achat effectué.';

  @override
  String get trialStartedTitle => 'Essai gratuit lancé.';

  @override
  String get successWelcome =>
      'Bienvenue dans Astute+. Les cinq cartes du jour sont prêtes.';

  @override
  String successWelcomeNamed(String name) {
    return 'Bienvenue dans Astute+, $name. Les cinq cartes du jour sont prêtes.';
  }

  @override
  String get successWelcomeTomorrow =>
      'Bienvenue dans Astute+. Les cinq de demain sont toutes à toi.';

  @override
  String successWelcomeTomorrowNamed(String name) {
    return 'Bienvenue dans Astute+, $name. Les cinq de demain sont toutes à toi.';
  }

  @override
  String get successFiveCards => '5 cartes par jour';

  @override
  String get successArchive => 'Toutes les archives';

  @override
  String successPlanName(String plan) {
    return 'Astute+ $plan';
  }

  @override
  String successFreeUntil(String date, String price, String suffix) {
    return 'Gratuit jusqu’au $date, puis $price$suffix';
  }

  @override
  String successRenewsLine(String date, String price, String suffix) {
    return 'Renouvellement le $date · $price$suffix';
  }

  @override
  String get successReceipt => 'Reçu';

  @override
  String get letsStart => 'C’est parti';

  @override
  String successFootFirstCharge(String date) {
    return 'Premier prélèvement le $date · résiliable à tout moment';
  }

  @override
  String successFootRenews(String date) {
    return 'Renouvellement le $date · résiliable à tout moment';
  }

  @override
  String get tryToday => 'À ESSAYER AUJOURD’HUI';

  @override
  String minutesShort(int n) {
    return '$n MIN';
  }

  @override
  String get sideOr => 'ou';

  @override
  String get nextStep => 'Étape suivante';

  @override
  String get showAllSteps => 'Tout voir';

  @override
  String get revealSeePicture => 'Voir le schéma';

  @override
  String get revealPlayScene => 'Essaie toi-même';

  @override
  String get revealBackToAnswer => 'Retour à la réponse';

  @override
  String get revealShowWorking => 'Voir le raisonnement';

  @override
  String get sceneLockIn => 'Valider';

  @override
  String get placeItDrag => 'Fais glisser le long de la règle.';

  @override
  String get placeItHappy => 'Ça te va ?';

  @override
  String get placeItEstimate => 'Ton estimation';

  @override
  String get placeItNotSet => 'pas encore placée';

  @override
  String get placeItLock => 'Valider mon estimation';

  @override
  String get sceneYou => 'TOI';

  @override
  String get sceneTruth => 'RÉEL';

  @override
  String get sceneTryAgain => 'Recommencer';

  @override
  String get sceneDrawHint => 'Dessine ton idée du doigt';

  @override
  String get sceneHoldHint => 'Maintiens appuyé';

  @override
  String get sceneSwipeHint => 'Glisse ou touche';

  @override
  String get sceneCluesHint =>
      'Choisis maintenant ou retourne l\'indice suivant';

  @override
  String get sceneNextClue => 'Indice suivant';

  @override
  String get sceneTranslateHint => 'Touche une expression surlignée';

  @override
  String get sceneTrickHint => 'Touche la partie qui trompe';

  @override
  String get sceneWhyHint => 'Continue, jusqu\'à la racine';

  @override
  String get sceneTapToPick => 'Touche ton choix';

  @override
  String get sceneShowMe => 'Montre-moi';

  @override
  String get sceneYourGuess => 'Ton idée';

  @override
  String sceneNOfM(int n, int m) {
    return '$n sur $m';
  }

  @override
  String get reportProblem => 'Signaler un problème';

  @override
  String get reportedThanks => 'Signalé. Merci.';

  @override
  String get reportTitle => 'Qu\'est-ce qui ne va pas sur cette carte ?';

  @override
  String get reportLead =>
      'Nous vérifions chaque signalement dans les sources et corrigeons la carte.';

  @override
  String get reportFact => 'Un fait est faux';

  @override
  String get reportAnswer => 'La réponse donnée comme juste est fausse';

  @override
  String get reportSource => 'La source ne le confirme pas';

  @override
  String get reportUnclear => 'C\'est confus';

  @override
  String get reportTypo => 'Une coquille ou une ligne cassée';

  @override
  String get reportOther => 'Autre chose';

  @override
  String get reportNoteHint => 'Ce qui peut nous aider à vérifier (facultatif)';

  @override
  String get reportSend => 'Envoyer';

  @override
  String get reportSentToast => 'Merci. Nous allons vérifier.';

  @override
  String get journeyPointsOff => 'points d\'écart';

  @override
  String journeyOffNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Encore $n réponses avec ta certitude, et on le mesure.',
      one: 'Encore une réponse avec ta certitude, et on le mesure.',
    );
    return '$_temp0';
  }

  @override
  String get journeyYourScore => 'Ton score';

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
    return '+$n en 4 semaines';
  }

  @override
  String journeyWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Cette semaine, pour l\'instant, tu as gagné $n points.',
      one: 'Cette semaine, pour l\'instant, tu as gagné $n point.',
    );
    return '$_temp0';
  }

  @override
  String journeyWeekOf(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'La semaine du $date, tu as gagné $n points.',
      one: 'La semaine du $date, tu as gagné $n point.',
    );
    return '$_temp0';
  }

  @override
  String journeyCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes',
      one: '$n carte',
    );
    return '$_temp0';
  }

  @override
  String journeyScoreCaption(String date) {
    return 'Ton score à la fin de chaque semaine depuis le $date. Touche un point pour voir cette semaine.';
  }

  @override
  String journeyLevelOf(int n, int of) {
    return 'Niveau $n sur $of';
  }

  @override
  String journeyStepFrom(String what, String rung) {
    return '$what\navant $rung';
  }

  @override
  String journeyToGoCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes',
      one: '$n carte',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n réponses',
      one: '$n réponse',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n réponses avec ta certitude',
      one: '$n réponse avec ta certitude',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes retenues',
      one: '$n carte retenue',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '$n point',
    );
    return '$_temp0';
  }

  @override
  String get journeyWorth => 'Équivalent';

  @override
  String journeyBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n essais',
      one: '$n essai',
    );
    return '$_temp0';
  }

  @override
  String journeyOrDocumentaries(int h) {
    return 'ou $h h de documentaires';
  }

  @override
  String journeyToFirstBook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'encore $n avant le premier essai',
      one: 'encore $n avant le premier essai',
    );
    return '$_temp0';
  }

  @override
  String get journeyInARow => 'D\'affilée';

  @override
  String journeyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours',
      one: '$n jour',
    );
    return '$_temp0';
  }

  @override
  String journeyBestActive(int best, int active, int days) {
    return 'Record $best · $active sur $days';
  }

  @override
  String journeySubjectsOf(int n, int of) {
    return '$n sur $of';
  }

  @override
  String journeySubjectsDashed(String month) {
    return 'sujets · pointillés : $month';
  }

  @override
  String get journeySubjects => 'sujets';

  @override
  String get journeyHowHard => 'Difficulté';

  @override
  String get journeyOfThree => 'sur 3';

  @override
  String get journeyHardNow => 'Les cartes que tu ouvres.';

  @override
  String journeyHardThen(String v, String month) {
    return 'Les cartes que tu ouvres. $v en $month';
  }

  @override
  String get journeyReadingTime => 'Temps de lecture';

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
    return '$now min par semaine, contre $was min au début';
  }

  @override
  String journeyMinThisWeek(int m) {
    return '$m min cette semaine';
  }

  @override
  String journeyPointsOffFrom(int was) {
    return 'points d\'écart, contre $was';
  }

  @override
  String journeyRungOrLess(String rung, int n) {
    return '$rung · $n max';
  }

  @override
  String get journeyRightWhenSure => 'Juste quand tu es sûr';

  @override
  String journeyFromIn(String v, String month) {
    return 'Contre $v en $month';
  }

  @override
  String get journeyMovesTitle => 'Pièges que tu repères';

  @override
  String get journeySureEmpty => 'Apparaît dès que tu réponds à 80 % ou plus.';

  @override
  String get journeyMovesEmpty =>
      'Apparaît dès que tu repères un piège sur deux cartes.';

  @override
  String get journeyMissedEmpty =>
      'Six réponses dans un deuxième sujet, et il est mesuré.';

  @override
  String get journeyFillsAsYouRead => 'Se remplit à mesure que tu lis.';

  @override
  String journeyOfN(int n) {
    return 'sur $n';
  }

  @override
  String journeyNewest(String name) {
    return 'Dernier : $name';
  }

  @override
  String journeyStillWithYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'cartes encore avec toi',
      one: 'carte encore avec toi',
    );
    return '$_temp0';
  }

  @override
  String journeyRecallDays(int right, int of, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: 'un jour',
    );
    return '$right sur $of après $_temp0';
  }

  @override
  String journeyRecallWeeks(int right, int of, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semaines',
      one: 'une semaine',
    );
    return '$right sur $of après $_temp0';
  }

  @override
  String journeyActiveDays(int active, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '$days jour',
    );
    return '$active sur $_temp0';
  }

  @override
  String get journeyMostlyMorning => 'Surtout le matin';

  @override
  String get journeyMostlyAfternoon => 'Surtout l\'après-midi';

  @override
  String get journeyMostlyEvening => 'Surtout le soir';

  @override
  String get journeyMostlyNight => 'Surtout la nuit';

  @override
  String get journeyInTime => 'Dans le temps';

  @override
  String journeyYears(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString ans';
  }

  @override
  String journeyFromEra(String era) {
    return 'depuis $era jusqu\'à nos jours';
  }

  @override
  String get journeyEraAncient => 'l\'Antiquité';

  @override
  String get journeyEraMedieval => 'le Moyen Âge';

  @override
  String get journeyEraEarlyModern => 'le XVIe siècle';

  @override
  String get journeyEraNineteenth => 'le XIXe siècle';

  @override
  String get journeyEraTwentieth => 'le XXe siècle';

  @override
  String get journeyEraRecent => '2000';

  @override
  String get journeyInPlace => 'Dans le monde';

  @override
  String journeyRegions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n régions',
      one: '$n région',
    );
    return '$_temp0';
  }

  @override
  String journeyPlacesAndSpace(String list) {
    return '$list et l\'espace';
  }

  @override
  String get journeyRegionAmericas => 'Amériques';

  @override
  String get journeyRegionEurope => 'Europe';

  @override
  String get journeyRegionAsia => 'Asie';

  @override
  String get journeyRegionOceania => 'Océanie';

  @override
  String get journeyRegionAfrica => 'Afrique';

  @override
  String get journeyRegionMiddleEast => 'Moyen-Orient';

  @override
  String get journeyTopics => 'Thèmes';

  @override
  String journeyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rencontrés',
      one: '$n rencontré',
    );
    return '$_temp0';
  }

  @override
  String journeyTopicsMost(int n, String subject) {
    return 'dont $n en $subject';
  }

  @override
  String get journeyWords => 'Mots';

  @override
  String journeyNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nouveaux',
      one: '$n nouveau',
    );
    return '$_temp0';
  }

  @override
  String get anotherOne => 'Une autre';

  @override
  String answerIs(String said) {
    return 'Réponse : $said';
  }

  @override
  String get answeredAlready => 'Déjà répondue';

  @override
  String get anyCard =>
      'N\'importe quel sujet, n\'importe quelle étagère, une carte';

  @override
  String betN(int n) {
    return 'Miser $n';
  }

  @override
  String get betWord => 'Miser';

  @override
  String get biggerLabel => 'Plus grand';

  @override
  String get biggerYouGotIt => 'Plus grand · bien vu';

  @override
  String cameBackAfterDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Après $n jours',
      one: 'Après un jour',
    );
    return '$_temp0';
  }

  @override
  String get cameBackAfterWeek => 'Après une semaine';

  @override
  String cameBackAfterWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Après $n semaines',
      one: 'Après une semaine',
    );
    return '$_temp0';
  }

  @override
  String get check => 'Vérifier';

  @override
  String closerDone(String said, int right, int steps) {
    return 'C\'est $said. Tu en as eu $right sur $steps.';
  }

  @override
  String closerNoLess(String v) {
    return 'Non : c\'est moins de $v.';
  }

  @override
  String closerNoMore(String v) {
    return 'Non : c\'est plus de $v.';
  }

  @override
  String get closerStart => 'Trois étapes pour s\'en approcher.';

  @override
  String closerYesLess(String v) {
    return 'Oui : c\'est moins de $v.';
  }

  @override
  String closerYesMore(String v) {
    return 'Oui : c\'est plus de $v.';
  }

  @override
  String get didYouKnow => 'Le savais-tu ?';

  @override
  String get didYouKnowLine =>
      'Retourne-la, puis : nouveau pour toi, ou tu le savais ?';

  @override
  String get dragToSet => 'Fais glisser';

  @override
  String get dykAgain => 'Encore';

  @override
  String dykKnew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n que tu savais',
      one: '1 que tu savais',
      zero: 'Aucune que tu savais',
    );
    return '$_temp0';
  }

  @override
  String dykNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nouvelles pour toi',
      one: '1 nouvelle pour toi',
      zero: 'Rien de nouveau aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get eraShortAncient => 'Antiquité';

  @override
  String get eraShortEarlyModern => '1500–1800';

  @override
  String get eraShortMedieval => 'Moyen Âge';

  @override
  String get eraShortNineteenth => 'XIXe siècle';

  @override
  String get eraShortRecent => 'XXIe siècle';

  @override
  String get eraShortTwentieth => 'XXe siècle';

  @override
  String get fewCards => 'En quelques cartes';

  @override
  String get fewCardsLine =>
      'Quand une seule carte ne suffit pas à l\'expliquer';

  @override
  String get firstLabel => 'Dès';

  @override
  String get forYouNow => 'Pour toi, maintenant';

  @override
  String get hardBadge => 'Difficile';

  @override
  String hidesIn(String where) {
    return 'Thème : $where';
  }

  @override
  String get howSure => 'À quel point j\'en suis sûr, et pourquoi ?';

  @override
  String inRange(int pts, String said) {
    return 'Dans la fourchette : +$pts points. C\'est $said.';
  }

  @override
  String inYourMoves(int n) {
    return 'Dans tes coups · $n×';
  }

  @override
  String itIs(String said) {
    return 'C\'est $said.';
  }

  @override
  String get knewIt => 'Je savais';

  @override
  String get less => 'Moins';

  @override
  String get lookFirst => 'Regarde le graphique avant de croire le titre.';

  @override
  String minutesLabel(int n) {
    return '$n min';
  }

  @override
  String missedRange(String said) {
    return 'Raté : c\'est $said.';
  }

  @override
  String get modeBigger => 'Lequel est plus grand ?';

  @override
  String get modeCloser => 'De plus en plus près';

  @override
  String get modePick => 'Choisis';

  @override
  String get modeRange => 'Parie sur une fourchette';

  @override
  String get modeSlide => 'Fais glisser';

  @override
  String get modeStake => 'Place ta mise';

  @override
  String get monthShelfLine =>
      'Un nouveau sujet chaque mois, le même pour tous';

  @override
  String moodMeta(int cards, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards cartes',
      one: '$cards carte',
    );
    return '$_temp0 · $minutes min';
  }

  @override
  String get moodTime => 'Le temps que tu as';

  @override
  String get moodTitle => 'Ton humeur, tes minutes';

  @override
  String get moodTone => 'Ton';

  @override
  String get more => 'Plus';

  @override
  String moreOrLess(String v) {
    return 'Plus ou moins de $v ?';
  }

  @override
  String get moveComparedToWhat => 'Beaucoup ou peu ?';

  @override
  String get moveComparedToWhatLine =>
      '« +30 % » ne veut rien dire tant que tu ne sais pas : par rapport à quoi ?';

  @override
  String get askingTitle => 'Une question par sujet';

  @override
  String askingIn(String subject) {
    return 'Questions en $subject';
  }

  @override
  String get askingLine =>
      'Les mêmes pour tous. Réponds d\'abord, puis vois pourquoi';

  @override
  String get moveSampling => 'Qui manque dans les données ?';

  @override
  String get moveSamplingLine =>
      'Toute statistique compte certains et en oublie d\'autres. Qui manque peut renverser la réponse';

  @override
  String nOfM(int at, int of) {
    return '$at sur $of';
  }

  @override
  String get newMove => 'Nouveau pour toi';

  @override
  String get newToMe => 'Nouveau pour moi';

  @override
  String get notEnoughPoints => 'Pas assez de points';

  @override
  String get notSureLine => 'Une carte de n\'importe où dans Astute';

  @override
  String get notSureTitle => 'Tu ne sais pas par où commencer ?';

  @override
  String get openWord => 'Ouvrir';

  @override
  String get pickOneFirst => 'Choisis d\'abord';

  @override
  String rangeWidth(int w, int pts) {
    return '±$w · $pts pts';
  }

  @override
  String get rightLastTime => 'Juste la dernière fois';

  @override
  String get sayFalse => 'Faux';

  @override
  String get sayTrue => 'Vrai';

  @override
  String get seriesAnchors => 'Premières impressions';

  @override
  String get seriesGrowth => 'Des nombres qui s\'emballent';

  @override
  String seriesMeta(int n, int m) {
    return '$n cartes · environ $m min';
  }

  @override
  String get seriesOdds => 'Des probabilités qui mentent';

  @override
  String get seriesRetold => 'L\'histoire, racontée autrement';

  @override
  String seriesStrand(String name) {
    return '$name, en quelques cartes';
  }

  @override
  String get seriesStudies => 'Pourquoi les études trompent';

  @override
  String showAllN(int n) {
    return 'Tout afficher ($n)';
  }

  @override
  String get showFewer => 'Afficher moins';

  @override
  String get sixtyAgain => 'Rejouer';

  @override
  String sixtyIn(int s) {
    return 'en $s secondes';
  }

  @override
  String get sixtyLine => 'Huit vrai ou faux. Fie-toi à ton instinct';

  @override
  String get sixtyPerfect => 'Les huit justes.';

  @override
  String sixtyScore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n justes pour l\'instant',
      one: '1 juste pour l\'instant',
      zero: 'Aucune juste pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get sixtySecondsFor => 'secondes pour huit\nvrai ou faux';

  @override
  String sixtySecondsLeft(int s) {
    return '$s s';
  }

  @override
  String get sixtyStart => 'Commencer';

  @override
  String get sixtyTimeUp => 'avant la fin du temps';

  @override
  String get sixtyTitle => 'Soixante secondes';

  @override
  String slideOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tu étais à $n points.',
      one: 'Tu étais à 1 point.',
      zero: 'Pile.',
    );
    return '$_temp0';
  }

  @override
  String get stakeLabel => 'Mise';

  @override
  String stepOf(int at, int of) {
    return 'Étape $at sur $of';
  }

  @override
  String get surpriseMe => 'Surprends-moi';

  @override
  String get tapIfBigger => 'Touche si plus grand';

  @override
  String get tapToTurn => 'Touche pour la retourner';

  @override
  String get tfRight => 'Juste. Ouvre-la pour savoir pourquoi.';

  @override
  String tfWrong(String side) {
    return 'C\'est $side. Ouvre-la pour savoir pourquoi.';
  }

  @override
  String theAnswer(String said) {
    return 'La réponse : $said.';
  }

  @override
  String leanHint(String or) {
    return 'Glisse le « $or » jusqu\'à ta position';
  }

  @override
  String leanHow(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '1': 'un peu',
      '2': 'tout compte fait',
      '3': 'fermement',
      'other': 'à fond',
    });
    return '$_temp0';
  }

  @override
  String leanSays(String side, String how) {
    return '$side, $how';
  }

  @override
  String leanTook(String side) {
    return 'Tu as pris $side';
  }

  @override
  String leanVerdict(String says) {
    return '$says. Ouvre-la pour l\'autre camp.';
  }

  @override
  String get spotTitle => 'Trouve la fausse';

  @override
  String get spotLine =>
      'Quatre affirmations. Trois sont vraies, une est fausse.';

  @override
  String get spotPrompt => 'Touche celle que tu crois fausse';

  @override
  String get spotConfirm => 'C\'est elle, la fausse';

  @override
  String get spotFound => 'Trouvé. Les trois autres sont vraies.';

  @override
  String get spotMissed =>
      'Pas celle-là : elle est vraie. La fausse est barrée.';

  @override
  String get spotWhy => 'Touches-en une pour lire pourquoi';

  @override
  String get spotYours => 'Ton choix';

  @override
  String get todayLabel => 'Aujourd\'hui';

  @override
  String get toneCurious => 'Curieux';

  @override
  String get toneLight => 'Léger';

  @override
  String get toneSerious => 'Sérieux';

  @override
  String get toneTough => 'Corsé';

  @override
  String get unmaskBack => 'Le montrer tel que publié';

  @override
  String get unmaskFlipped => 'Le remettre à l\'endroit';

  @override
  String get unmaskLine => 'Mêmes chiffres, autre image';

  @override
  String get unmaskStretched => 'Prendre une échelle juste';

  @override
  String get unmaskTitle => 'Démasque le graphique';

  @override
  String get unmaskTotals => 'Rendre la comparaison juste';

  @override
  String get unmaskTruncated => 'Démarrer l\'axe à zéro';

  @override
  String get unmaskWindow => 'Montrer toute la série';

  @override
  String get unmaskMisleadTitle => 'Graphiques trompeurs';

  @override
  String get unmaskMisleadLine =>
      'Les chiffres sont vrais. Le piège est dans le dessin.';

  @override
  String get unmaskAsk => 'Ce graphique trompe. Tu vois comment ?';

  @override
  String get unmaskShowTrick => 'Montrer le piège';

  @override
  String get unmaskHideTrick => 'Cacher le piège';

  @override
  String get unmaskOriginal => 'Original';

  @override
  String get unmaskCorrected => 'Corrigé';

  @override
  String unmaskTrickTruncated(String from) {
    return 'L\'axe commence à $from, pas à zéro.';
  }

  @override
  String unmaskTrickZoomed(String low, String high) {
    return 'L\'axe ne va que de $low à $high : un petit changement paraît énorme.';
  }

  @override
  String unmaskTrickWide(String low, String high) {
    return 'L\'axe va de $low à $high : un vrai changement paraît plat.';
  }

  @override
  String unmaskTrickWindow(String shown, String all) {
    return 'Il ne montre que $shown, alors que les données couvrent $all.';
  }

  @override
  String get unmaskTrickTotals =>
      'Il compare des totaux bruts, pas une mesure équitable.';

  @override
  String get unmaskTrickFlippedRise =>
      'L\'axe est à l\'envers : une hausse ressemble à une baisse.';

  @override
  String get unmaskTrickFlippedFall =>
      'L\'axe est à l\'envers : une baisse ressemble à une hausse.';

  @override
  String get whatIfTrue => 'Et si c\'était vrai ?';

  @override
  String get whatIfTrueLine =>
      'Des cartes qui continuent d\'agir une fois fermées';

  @override
  String get whatYouBelieve => 'Ce que tu crois';

  @override
  String get wrongLastTime => 'Ratée la dernière fois';

  @override
  String youLose(int n) {
    return 'Tu perds $n.';
  }

  @override
  String youWin(int n) {
    return 'Tu gagnes $n.';
  }

  @override
  String get yourPick => 'Ton choix';

  @override
  String placeNearYou(String place) {
    return 'Près de chez toi · $place';
  }

  @override
  String placeYourRegion(String place) {
    return 'Ta région · $place';
  }

  @override
  String placeYourCountry(String place) {
    return 'Ton pays · $place';
  }

  @override
  String get sundayOneMore => 'Dimanche : une de plus, choisie pour toi';

  @override
  String get whereYouLive => 'Là où tu vis';

  @override
  String get whereYouLiveLine =>
      'D\'abord ta ville, puis ta région, puis ton pays';

  @override
  String get whereYouLiveAsk =>
      'Des cartes sur ta ville, ta région et ton pays : une par jour au plus, et cette étagère. Seule la ville est gardée, jamais l\'endroit exact où tu es.';

  @override
  String get whereYouLiveSwitchOn => 'Activer';

  @override
  String get gateUpdateTitle => 'Mets Astute à jour';

  @override
  String gateUpdateLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'La nouvelle t’attend sur l’App Store',
      'google': 'La nouvelle t’attend sur Google Play',
      'other': 'La nouvelle t’attend dans ta boutique d’applis',
    });
    return 'Cette version ne peut plus continuer. $_temp0, avec tes cartes et ta série telles que tu les as laissées.';
  }

  @override
  String get gateUpdateButton => 'Mettre à jour';

  @override
  String get gateSoftTitle => 'Une nouvelle version d’Astute est prête';

  @override
  String gateSoftLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Elle t’attend sur l’App Store.',
      'google': 'Elle t’attend sur Google Play.',
      'other': 'Elle t’attend dans ta boutique d’applis.',
    });
    return '$_temp0 La mise à jour ne prend qu’un instant, et tes cartes et ta série restent telles quelles.';
  }

  @override
  String get gateSoftLater => 'Plus tard';

  @override
  String get gatePauseTitle => 'Astute fait une petite pause';

  @override
  String get gatePauseLine =>
      'Nous réglons quelque chose en coulisses. Tout ce que tu as fait est en sécurité. Réessaie d’ici peu.';

  @override
  String get gatePauseTrying => 'Nouvel essai…';

  @override
  String get gatePauseStill =>
      'Toujours en pause. Réessaie dans quelques minutes.';

  @override
  String purposeReadOrDoCount(int toDo, int toRead) {
    return '$toDo à faire, $toRead à lire';
  }

  @override
  String purposeShelfCount(int toDo, int toRead) {
    return '$toDo à faire · $toRead à lire';
  }

  @override
  String get purposeFilterToRead => 'À lire';

  @override
  String get purposeFilterToDo => 'À faire';

  @override
  String purposeVerb(String verb) {
    String _temp0 = intl.Intl.selectLogic(verb, {
      'trueFalse': 'Vrai ou faux',
      'pick': 'Choisis',
      'typeNumber': 'Tape un nombre',
      'bet': 'Parie sur le nombre',
      'side': 'Choisis ton camp',
      'youFirst': 'Toi d\'abord',
      'moveIt': 'Bouge et regarde',
      'whatNext': 'Et ensuite ?',
      'spotTrick': 'Repère le piège',
      'drawIt': 'Dessine-le',
      'sortThem': 'Trie-les',
      'putInOrder': 'Remets dans l\'ordre',
      'holdIt': 'Maintiens appuyé',
      'growSample': 'Agrandis l\'échantillon',
      'askWhy': 'Demande pourquoi',
      'sayPlainly': 'Dis-le simplement',
      'pairUp': 'Associe-les',
      'followClues': 'Suis les indices',
      'look': 'Regarde',
      'listen': 'Écoute',
      'other': '$verb',
    });
    return '$_temp0';
  }

  @override
  String purposeVerbRead(int n) {
    return 'Lire · $n min';
  }

  @override
  String get purposeCommitNote =>
      'Réponds ici, puis ouvre la carte pour voir si tu avais raison. Une réponse à laquelle tu t\'engages reste plus longtemps.';

  @override
  String get purposeCommitTitle => 'Réponds d\'abord';

  @override
  String get purposeCommitLine => 'Dis ce que tu penses, puis ouvre la carte';

  @override
  String get purposeInYourHeadLine => 'Un nombre à trouver de tête';

  @override
  String get purposeInYourHead => 'De tête';

  @override
  String get purposeMoveKicker => 'Un coup';

  @override
  String purposeMoveNew(int points) {
    return 'Nouveau · +$points quand tu le maîtrises';
  }

  @override
  String purposeMoveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Taux de base',
      'survivorship': 'Survivant',
      'regression': 'Retour à la moyenne',
      'confirmation': 'Confirmation',
      'anchoring': 'Ancrage',
      'sampling': 'Échantillon',
      'confounding': 'Facteur caché',
      'counterfactual': 'Par rapport à quoi',
      'multipleComparisons': 'Tests multiples',
      'availability': 'Disponibilité',
      'sunkCost': 'Coût irrécupérable',
      'conjunction': 'Conjonction',
      'conditional': 'Probabilité conditionnelle',
      'independence': 'Indépendance',
      'coincidence': 'Coïncidence',
      'exponential': 'Croissance exponentielle',
      'reflection': 'La réponse rapide',
      'simpson': 'Agrégats',
      'estimation': 'Estimation',
      'computation': 'Le calcul',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'La fiabilité d\'un test n\'est pas la probabilité que tu sois concerné',
      'survivorship': 'Les données que tu as sont celles qui ont survécu',
      'regression': 'Les extrêmes reviennent d\'eux-mêmes vers la moyenne',
      'confirmation': 'Chercher un oui n\'est pas un test',
      'anchoring': 'Le premier chiffre annoncé déplace tous les suivants',
      'sampling':
          'Qui se retrouve dans l\'échantillon décide de ce qu\'il peut dire',
      'confounding': 'Une autre cause produit peut-être les deux',
      'counterfactual': 'Un changement ne veut rien dire sans groupe témoin',
      'multipleComparisons': 'Teste assez de choses et l\'une passera',
      'availability': 'Facile à imaginer ne veut pas dire fréquent',
      'sunkCost': 'Ce qui est dépensé est dépensé ; seul le reste se décide',
      'conjunction':
          'Le détail rend une histoire plus crédible et moins probable',
      'conditional': 'Ce qu\'on t\'a dit change les chances',
      'independence': 'Le hasard n\'a pas de mémoire',
      'coincidence': 'Le rare devient courant quand les essais sont nombreux',
      'exponential': 'Personne n\'a l\'intuition du doublement',
      'reflection': 'La réponse qui vient en premier est celle à vérifier',
      'simpson': 'Un tout peut pencher là où aucune partie ne penche',
      'estimation': 'Découpe l\'impossible en choses que tu peux estimer',
      'computation': 'Un problème que tu peux vraiment finir',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveAsk(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'C\'était fréquent au départ ?',
      'survivorship': 'Qu\'est-ce qui n\'est jamais entré dans les données ?',
      'regression': 'Est-ce juste un extrême qui revient ?',
      'confirmation': 'Qu\'est-ce qui me donnerait tort ?',
      'anchoring': 'Quel chiffre est venu en premier ?',
      'sampling': 'Qui a été compté ?',
      'confounding': 'Qu\'est-ce qui pourrait causer les deux ?',
      'counterfactual': 'Par rapport à quoi ?',
      'multipleComparisons': 'Combien de choses a-t-on essayées ?',
      'availability': 'C\'est fréquent, ou juste facile à imaginer ?',
      'sunkCost': 'Que reste-t-il à décider à partir d\'ici ?',
      'conjunction': 'Chaque détail le rend-il moins probable ?',
      'conditional': 'Qu\'est-ce que le savoir change ?',
      'independence': 'Le dernier résultat change-t-il le suivant ?',
      'coincidence': 'Combien de chances y avait-il ?',
      'exponential': 'Que se passe-t-il quand ça double encore ?',
      'reflection': 'La première réponse est-elle la bonne ?',
      'simpson': 'Chaque partie penche-t-elle du même côté ?',
      'estimation': 'Que puis-je estimer en chemin ?',
      'computation': 'Puis-je le calculer pas à pas ?',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String get purposeStepAbove => 'Une marche au-dessus';

  @override
  String get purposeStepAboveLine =>
      'Plus difficile que ce que tu lis d\'habitude';

  @override
  String purposeThinTitle(String subject) {
    return 'Ce que tu lis le moins : $subject';
  }

  @override
  String purposeThinLine(int percent, String subject) {
    return '$percent % de $subject lu, ton plus faible';
  }

  @override
  String get purposeOtherSide => 'L\'autre camp';

  @override
  String get purposeOtherSideLine =>
      'Tu as choisi ton camp. Voici le meilleur argument contre';

  @override
  String purposeYouSaid(String side) {
    return 'Tu as dit $side';
  }

  @override
  String purposeCaseFor(String side) {
    return 'Les arguments du « $side »';
  }

  @override
  String get purposeMechanism => 'Le mécanisme';

  @override
  String purposeMovingUpdated(String date) {
    return 'Mis à jour le $date';
  }

  @override
  String get purposeMovingYears => 'Peut changer d\'ici quelques années';

  @override
  String get purposeMovingMonths => 'Peut changer cette année';

  @override
  String get purposeWhy => 'Ah, c\'est donc pour ça';

  @override
  String get purposeWhyLine => 'Un mécanisme, expliqué jusqu\'au déclic';

  @override
  String purposeWhyBand(int n) {
    return 'Le pourquoi · $n min';
  }

  @override
  String get purposeMe => 'C\'est moi';

  @override
  String get purposeMeLine => 'Ce que tu fais sans t\'en rendre compte';

  @override
  String get purposeMeFooter => 'Marque les cartes où tu te reconnais.';

  @override
  String purposeMeMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes marquées « C\'est moi ».',
      one: 'Une carte marquée « C\'est moi ».',
    );
    return '$_temp0';
  }

  @override
  String get purposeAboutYou => 'Nouveau pour moi, et sur moi';

  @override
  String get purposeAboutYouLine => 'Ton corps, ta santé, tes probabilités';

  @override
  String get purposeHeadline => 'Dans un titre';

  @override
  String get purposeHeadlineLine =>
      'Des études et des affirmations qui sonnent mieux qu\'elles ne sont';

  @override
  String get purposeTheClaim => 'L\'affirmation';

  @override
  String get purposeNumber => 'Dans un chiffre';

  @override
  String get purposeNumberLine =>
      'Des probabilités et des pourcentages à regarder deux fois';

  @override
  String get purposeOutOfWhat => 'Sur combien ?';

  @override
  String get purposeOffer => 'Dans une offre';

  @override
  String get purposeOfferLine =>
      'Les prix, les bonnes affaires et qui paie vraiment';

  @override
  String get purposeArgument => 'Dans un argument';

  @override
  String get purposeArgumentLine => 'Là où le raisonnement dérape';

  @override
  String purposeKeepHeading(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Une question qui démasque presque tout ça',
      '2': 'Deux questions qui démasquent presque tout ça',
      '3': 'Trois questions qui démasquent presque tout ça',
      '4': 'Quatre questions qui démasquent presque tout ça',
      '5': 'Cinq questions qui démasquent presque tout ça',
      'other': '$n questions qui démasquent presque tout ça',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Argent',
      'work': 'Travail et temps',
      'clock': 'Temps',
      'body': 'Ton corps',
      'relationships': 'Relations',
      'belief': 'Ce que tu crois',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeQuestion(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Est-ce que je paie pour ce que j\'utilise vraiment ?',
      'work': 'Qu\'est-ce qui rendrait demain plus facile à commencer ?',
      'clock': 'Où passe vraiment mon temps ?',
      'body': 'Ce que je sais de mon corps est-il encore vrai ?',
      'relationships': 'De quoi mes proches ont-ils vraiment besoin ?',
      'belief': 'À quel point j\'en suis sûr, et pourquoi ?',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeChip(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Argent',
      'work': 'Travail',
      'clock': 'Temps',
      'body': 'Corps',
      'relationships': 'Relations',
      'belief': 'Ce que je crois',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get purposeLifeAsk => 'Sur quoi veux-tu de meilleures questions ?';

  @override
  String get purposeLifeFooter =>
      'Choisis-en autant que tu veux, et les cartes qui en parlent s\'affichent ici.';

  @override
  String get purposeSpotTrick => 'Repère le piège';

  @override
  String get purposeSpotTrickLine => 'Quelle question le démasquerait ?';

  @override
  String get purposePlayed => 'Ce que tu as joué aujourd\'hui';

  @override
  String get purposePlayedOff => 'points d\'écart, en moyenne';

  @override
  String get purposePlayedTricks => 'pièges repérés';

  @override
  String get purposePlayedAnswered => 'répondues sur une étagère';

  @override
  String get purposePlayedFooter =>
      'Les réponses données sur une étagère comptent dans « Ton voyage », comme celles d\'Aujourd\'hui.';

  @override
  String purposeOf(int n, int of) {
    return '$n sur $of';
  }

  @override
  String purposeSetRead(int n, int of) {
    return '$n sur $of lues';
  }

  @override
  String purposeSetDone(int n) {
    return 'Les $n sont lues. De nouvelles rejoindront la série quand l\'étagère reviendra.';
  }

  @override
  String get purposeComplete => 'Complète';

  @override
  String get purposeStampsFooter => 'Chaque carte lue ajoute son timbre.';

  @override
  String get purposeSets => 'Tes séries';

  @override
  String get purposeSetsLine =>
      'Lire compte. Pas besoin de répondre pour compléter une série.';

  @override
  String get purposeTomorrow => 'Demain sur les étagères';

  @override
  String get purposeTomorrowLine =>
      'Les étagères changent chaque jour. Voici les prochaines';

  @override
  String get purposeEnd => 'Tu es tout en bas d\'Explorer';

  @override
  String get purposeEndLine => 'À demain';

  @override
  String get betsRangeTitle => 'Parie sur une fourchette';

  @override
  String get betsRangeLine =>
      'Plus elle est étroite, plus elle rapporte, si tu as raison';

  @override
  String betsRangeWidth(int w, int pts) {
    return '±$w · $pts pts';
  }

  @override
  String get betsBet => 'Miser';

  @override
  String betsInRange(int pts, String said) {
    return 'Dans la fourchette : +$pts points. C\'est $said.';
  }

  @override
  String betsMissedRange(String said) {
    return 'Raté : c\'est $said.';
  }

  @override
  String get betsYourGuess => 'Ton estimation';

  @override
  String get betsAnsweredAlready => 'Déjà répondue';

  @override
  String get betsOpenCard => 'Ouvrir la carte';

  @override
  String betsWalletSays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il te reste $n points aujourd\'hui',
      one: 'Il te reste 1 point aujourd\'hui',
      zero: 'Il ne te reste aucun point aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get betsSlipTitle => 'Ton ticket de paris';

  @override
  String betsSlipToday(String points) {
    return '$points aujourd\'hui';
  }

  @override
  String get betsSlipEmpty =>
      'Pas encore de pari. Chacun de tes paris arrive ici.';

  @override
  String get betsSlipTipTwice =>
      'Choisis étroit quand tu es sûr : ça rapporte deux fois plus.';

  @override
  String get betsSlipTipThrice =>
      'Choisis étroit quand tu es sûr : ça rapporte trois fois plus.';

  @override
  String betsSlipTipTimes(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: 'Choisis étroit quand tu es sûr : ça rapporte $times fois plus.',
    );
    return '$_temp0';
  }

  @override
  String betsSlipNarrow(int right, int n) {
    return 'Paris étroits gagnés : $right sur $n.';
  }

  @override
  String betsSlipSure(int right, int n, int pct) {
    return 'Juste $right fois sur $n, sûr à $pct % en moyenne.';
  }

  @override
  String get betsRight => 'Juste';

  @override
  String get betsWrong => 'Faux';

  @override
  String betsOneIn(String n) {
    return '1 sur $n';
  }

  @override
  String get betsOneInLabel => '1 sur';

  @override
  String betsScore(int right, int steps) {
    return '$right sur $steps';
  }

  @override
  String betsScoreSentence(int right, int steps) {
    return 'Tu en as eu $right sur $steps.';
  }

  @override
  String get betsStakeTitle => 'Place ta mise';

  @override
  String betsStakeLine(int points) {
    return '$points points par jour. Si tu gagnes, ta mise double';
  }

  @override
  String get betsStakeLabel => 'Mise';

  @override
  String betsBetN(int n) {
    return 'Miser $n';
  }

  @override
  String get betsPickFirst => 'Choisis d\'abord';

  @override
  String get betsNotEnough => 'Pas assez de points';

  @override
  String betsWin(int n) {
    return 'Tu gagnes $n.';
  }

  @override
  String betsLose(int n) {
    return 'Tu perds $n.';
  }

  @override
  String betsYouWereSure(int pct) {
    return 'Tu étais sûr à $pct %.';
  }

  @override
  String get betsFriendTitle => 'Parie avec un ami';

  @override
  String get betsFriendLine =>
      'Envoie une question, puis comparez vos estimations';

  @override
  String get betsFriendNote =>
      'Ton estimation reste sur ton téléphone. La carte part avec sa réponse : demande d\'abord la sienne.';

  @override
  String betsFriendNoteSaid(String said) {
    return 'Tu as dit $said. La carte part avec sa réponse : demande d\'abord son estimation.';
  }

  @override
  String get betsFriendSend => 'Envoyer à un ami';

  @override
  String get betsFriendCopy => 'Copier la question';

  @override
  String get betsFriendCopied => 'Question copiée';

  @override
  String get betsFriendAsk => 'Tu dirais quoi ?';

  @override
  String get betsNumberTitle => 'Ton nombre';

  @override
  String get betsNumberLine =>
      'Règle-le, bloque-le, vois de combien tu t\'es trompé';

  @override
  String get betsLock => 'Valider';

  @override
  String get betsSpotOn => 'Pile.';

  @override
  String betsCloseEnough(String by) {
    return 'Assez proche : tu étais à $by.';
  }

  @override
  String betsOffBy(String by) {
    return 'Tu étais à $by.';
  }

  @override
  String get betsYou => 'toi';

  @override
  String get betsAnswer => 'réponse';

  @override
  String get betsBiggerTitle => 'Lequel est plus grand ?';

  @override
  String get betsBiggerLine =>
      'Deux chiffres que tu peux calculer. Touche le plus grand';

  @override
  String get betsTapIfBigger => 'Touche si plus grand';

  @override
  String get betsBiggerGotIt => 'Plus grand · bien vu';

  @override
  String get betsBigger => 'Plus grand';

  @override
  String get betsYourPick => 'Ton choix';

  @override
  String get betsOr => 'ou';

  @override
  String get betsBiggerFoot =>
      'Chaque chiffre est la réponse d\'une carte. Une fois ton choix fait, touches-en un pour ouvrir sa carte.';

  @override
  String betsBiggerScore(int right, int n) {
    return 'Juste $right fois sur $n.';
  }

  @override
  String get betsCloserTitle => 'De plus en plus près';

  @override
  String betsCloserLine(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Deux étapes de plus ou moins pour cerner le nombre',
      '3': 'Trois étapes de plus ou moins pour cerner le nombre',
      '4': 'Quatre étapes de plus ou moins pour cerner le nombre',
      '5': 'Cinq étapes de plus ou moins pour cerner le nombre',
      'other': '$steps étapes de plus ou moins pour cerner le nombre',
    });
    return '$_temp0';
  }

  @override
  String betsCloserStart(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Deux étapes pour t\'en approcher.',
      '3': 'Trois étapes pour t\'en approcher.',
      '4': 'Quatre étapes pour t\'en approcher.',
      '5': 'Cinq étapes pour t\'en approcher.',
      'other': '$steps étapes pour t\'en approcher.',
    });
    return '$_temp0';
  }

  @override
  String betsMoreOrLess(String v) {
    return 'Plus ou moins de $v ?';
  }

  @override
  String betsStepOf(int at, int of) {
    return 'Étape $at sur $of';
  }

  @override
  String get betsMore => 'Plus';

  @override
  String get betsLess => 'Moins';

  @override
  String betsCloserYesMore(String v) {
    return 'Bonne réponse : c\'est plus de $v.';
  }

  @override
  String betsCloserYesLess(String v) {
    return 'Bonne réponse : c\'est moins de $v.';
  }

  @override
  String betsCloserNoMore(String v) {
    return 'Mauvaise réponse : c\'est plus de $v.';
  }

  @override
  String betsCloserNoLess(String v) {
    return 'Mauvaise réponse : c\'est moins de $v.';
  }

  @override
  String betsCloserExact(String said) {
    return 'C\'est exactement $said.';
  }

  @override
  String betsCloserDone(String said, int right, int steps) {
    return 'C\'est $said. Tu en as eu $right sur $steps.';
  }

  @override
  String get betsMagnitudeTitle => 'Ordres de grandeur';

  @override
  String get betsMagnitudeLine =>
      'Dix, mille ou un million ? Choisis la taille';

  @override
  String get betsMagnitudeRight => 'Bon ordre de grandeur.';

  @override
  String betsMagnitudeOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ordres de grandeur d\'écart.',
      one: 'Un ordre de grandeur d\'écart.',
    );
    return '$_temp0';
  }

  @override
  String get betsDayTitle => 'Le pari du jour';

  @override
  String get betsDayLine =>
      'Valide ton estimation, puis vois de combien tu t\'es trompé';

  @override
  String get betsDayTag => 'Pari du jour';

  @override
  String get betsDayTagSame => 'Pari du jour · le même pour tous';

  @override
  String get betsLockIn => 'Valider';

  @override
  String betsItIs(String said) {
    return 'C\'est $said.';
  }

  @override
  String betsPointsOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tu étais à $n points de pourcentage.',
      one: 'Tu étais à 1 point de pourcentage.',
      zero: 'Pile.',
    );
    return '$_temp0';
  }

  @override
  String screensQuoted(String text) {
    return '« $text »';
  }

  @override
  String get screensExpertTitle => 'Pense comme un expert';

  @override
  String get screensExpertLine =>
      'La question que chacun d\'eux pose toujours, et les cartes qui en ont besoin';

  @override
  String get screensExpertStatistician => 'Statisticien';

  @override
  String get screensExpertStatisticianAs => 'Pense comme un statisticien';

  @override
  String get screensExpertStatisticianAsks =>
      'Comparé à quoi, et sur combien ?';

  @override
  String get screensExpertEconomist => 'Économiste';

  @override
  String get screensExpertEconomistAs => 'Pense comme un économiste';

  @override
  String get screensExpertEconomistAsks => 'Qui paie, et à quoi renonce-t-on ?';

  @override
  String get screensExpertHistorian => 'Historien';

  @override
  String get screensExpertHistorianAs => 'Pense comme un historien';

  @override
  String get screensExpertHistorianAsks => 'Que savait-on à l\'époque ?';

  @override
  String get screensExpertDoctor => 'Médecin';

  @override
  String get screensExpertDoctorAs => 'Pense comme un médecin';

  @override
  String get screensExpertDoctorAsks =>
      'Est-ce fréquent, et qu\'est-ce que ça pourrait être d\'autre ?';

  @override
  String get screensExpertScientist => 'Scientifique';

  @override
  String get screensExpertScientistAs => 'Pense comme un scientifique';

  @override
  String get screensExpertScientistAsks =>
      'Comment saurait-on que c\'est faux ?';

  @override
  String get screensDotsTitle => 'Relie les points';

  @override
  String get screensDotsLine =>
      'Choisis un sujet pour voir où il croise les autres';

  @override
  String screensDotsMeets(int subjects, int cards) {
    String _temp0 = intl.Intl.pluralLogic(
      subjects,
      locale: localeName,
      other: 'Croise $subjects sujets',
      one: 'Croise $subjects sujet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'dans $cards cartes',
      one: 'dans $cards carte',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get screensDotsWhere => 'Là où ils se croisent';

  @override
  String get screensDotsWhereLine => 'Une question, deux façons de la regarder';

  @override
  String get screensAskTitle => 'Qu\'est-ce que tu veux comprendre ?';

  @override
  String get screensAskHint => 'Demande ce que tu veux, ou tape un mot';

  @override
  String get screensAskTry => 'Essaie';

  @override
  String get screensAskClear => 'Effacer la question';

  @override
  String screensAskFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes y répondent',
      one: '$n carte y répond',
    );
    return '$_temp0';
  }

  @override
  String get screensAskNone => 'Pas encore de carte là-dessus';

  @override
  String get screensAskNoneLine =>
      'Garde la question. Quand une carte y répondra, elle sera ici, sous la question.';

  @override
  String get screensAskKeep => 'Garder la question';

  @override
  String get screensAskKept => 'Gardée';

  @override
  String get screensAskedTitle => 'Tes questions';

  @override
  String get screensAskedLine => 'Et les cartes qui y ont répondu';

  @override
  String get screensAskedAnswered => 'La réponse';

  @override
  String get screensAskedWaiting =>
      'Aucune carte n\'y répond encore. Quand une le fera, elle sera ici.';

  @override
  String get screensAskedForget => 'Oublier cette question';

  @override
  String get screensAskedForgotten => 'Question oubliée';

  @override
  String get screensWhyTitle => 'Continue à demander pourquoi';

  @override
  String get screensWhyLine => 'Chaque réponse soulève la question suivante';

  @override
  String get screensWhyAsk => 'Pourquoi ?';

  @override
  String screensWhyBottom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pourquoi de profondeur.',
      one: '$n pourquoi de profondeur.',
    );
    return '$_temp0 Impossible de descendre plus bas.';
  }

  @override
  String get screensWhyAgain => 'Recommencer';

  @override
  String get screensWhyHoles => 'D\'autres terriers de lapin';

  @override
  String get screensWhyHolesLine => 'Chacun descend de quelques pourquoi';

  @override
  String screensWhyCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pourquoi',
      one: '$n pourquoi',
    );
    return '$_temp0';
  }

  @override
  String get screensWhyDeeper => 'Aller plus loin';

  @override
  String screensWhySource(String source) {
    return 'Source : $source';
  }

  @override
  String screensWhyDepth(int at, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      at,
      locale: localeName,
      other: '$at pourquoi',
      one: '$at pourquoi',
    );
    return '$_temp0 sur $of';
  }

  @override
  String get screensTimeTitle => 'À travers le temps';

  @override
  String get screensTimeLine =>
      'Une époque à la fois, jusqu\'à cette année. Fais glisser pour voyager';

  @override
  String get screensTimeCaption =>
      'Années avant aujourd\'hui. Chaque trait remonte dix fois plus loin.';

  @override
  String get screensTimeNow => 'Aujourd\'hui';

  @override
  String get screensTimeEarlier => 'Plus loin en arrière';

  @override
  String get screensTimeLater => 'Plus près d\'aujourd\'hui';

  @override
  String get screensEraAncient => 'Le monde antique';

  @override
  String get screensEraAncientWhen => 'Avant 500';

  @override
  String get screensEraMedieval => 'Le Moyen Âge';

  @override
  String get screensEraMedievalWhen => 'De 500 à 1500';

  @override
  String get screensEraEarlyModern => 'Les Temps modernes';

  @override
  String get screensEraEarlyModernWhen => 'De 1500 à 1800';

  @override
  String get screensEraNineteenth => 'Le XIXe siècle';

  @override
  String get screensEraNineteenthWhen => 'De 1800 à 1900';

  @override
  String get screensEraTwentieth => 'Le siècle dernier';

  @override
  String get screensEraTwentiethWhen => 'De 1900 à 2000';

  @override
  String get screensEraRecent => 'Ce siècle';

  @override
  String get screensEraRecentWhen => 'Depuis 2000';

  @override
  String get screensMindTitle => 'Change d\'avis';

  @override
  String get screensMindLine =>
      'Dis où tu te situes avant de lire, puis encore après';

  @override
  String get screensMindClaim => 'Affirmation';

  @override
  String get screensMindBefore => 'Avant de lire';

  @override
  String get screensMindTap => 'Touche là où tu te situes';

  @override
  String get screensMindKnow => 'Ce qu\'on sait';

  @override
  String get screensMindNow => 'Et maintenant ?';

  @override
  String get screensMindAgain => 'Touche encore';

  @override
  String screensMindLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '0': 'Pas du tout d\'accord',
      '1': 'Pas d\'accord',
      '2': 'Je ne sais pas',
      '3': 'D\'accord',
      'other': 'Tout à fait d\'accord',
    });
    return '$_temp0';
  }

  @override
  String screensMindToward(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n crans de plus vers ce que disent les preuves.',
      one: '$n cran de plus vers ce que disent les preuves.',
    );
    return '$_temp0';
  }

  @override
  String get screensMindSame => 'Comme avant. Une carte n\'est qu\'une carte.';

  @override
  String get screensMindAlready =>
      'Tu étais déjà du côté des preuves avant de les lire.';

  @override
  String get screensMindAway =>
      'Tu t\'éloignes des preuves. Ça vaut une deuxième lecture.';

  @override
  String get screensMindFirst =>
      'Dis d\'abord où tu te situes. Une touche, avant de lire.';

  @override
  String screensMindChanged(int changed, int total) {
    return 'Tu as changé d\'avis $changed fois sur $total.';
  }

  @override
  String get screensMindFoot =>
      'Un avis qui change, c\'est une carte qui a fait son travail.';

  @override
  String get screensSayTitle => 'Dis-le ce soir';

  @override
  String get screensSayLine =>
      'Une phrase à placer au dîner. Touche une fois que tu l\'as dite';

  @override
  String get screensSayTonight => 'La phrase du soir';

  @override
  String get screensSaySaid => 'Je l\'ai dite';

  @override
  String get screensSayDone => 'Dite';

  @override
  String screensSayWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tu as dit $n phrases cette semaine.',
      one: 'Tu as dit 1 phrase cette semaine.',
      zero: 'Rien dit cette semaine pour l\'instant.',
    );
    return '$_temp0';
  }

  @override
  String get screensSayCounts =>
      'Chaque phrase que tu dis compte aussi pour le Top de la semaine.';

  @override
  String get screensFrontName => 'The Astute';

  @override
  String get screensFrontEdition => 'Édition du jour';

  @override
  String get screensFrontSame => 'La même pour tous';

  @override
  String get screensFrontLead => 'À la une';

  @override
  String get screensFrontNumbers => 'En chiffres';

  @override
  String get screensFrontCorrections => 'Rectificatifs';

  @override
  String get screensFrontPuzzle => 'L\'énigme du jour';

  @override
  String get screensFrontEnd => 'C\'était l\'édition du jour';

  @override
  String get screensFrontTomorrow => 'Celle de demain sort au matin';

  @override
  String exploreDayRead(int read, int of) {
    return 'Aujourd\'hui : $read sur $of lues';
  }

  @override
  String exploreDayLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'encore $n',
      one: 'encore $n',
    );
    return '$_temp0';
  }

  @override
  String get exploreDayDone => 'toutes lues';

  @override
  String get exploreDayOpen => 'Aller aux cartes du jour';

  @override
  String get exploreGameNone =>
      'Rien à jouer ici pour l\'instant. Reviens demain.';

  @override
  String get challengesTitle => 'Défis';

  @override
  String get challengesLine =>
      'De courts exercices de jugement et d\'estimation, de quelques minutes chacun.';

  @override
  String challengesPage(int n, int of) {
    return 'Page $n sur $of';
  }

  @override
  String get gamePlay => 'Commencer';

  @override
  String get sixtyRules =>
      'Huit affirmations, vraies ou fausses, en une minute. Ce défi mesure la justesse de ton jugement quand le temps presse : c\'est ainsi que l\'on juge presque tout ce qu\'on lit.';

  @override
  String get sixtyReview => 'Les huit affirmations';

  @override
  String get gameRight => 'Bonne réponse';

  @override
  String get gameWrong => 'Mauvaise réponse';

  @override
  String get gameUnanswered => 'Pas de réponse';

  @override
  String get gameNext => 'Défi suivant';

  @override
  String sixtyShareHead(String date) {
    return 'Astute · Soixante secondes · $date';
  }

  @override
  String sixtyShareScore(int n, int of, int s) {
    return '$n sur $of justes · $s s';
  }

  @override
  String sixtySecondsLeftLabel(int s) {
    String _temp0 = intl.Intl.pluralLogic(
      s,
      locale: localeName,
      other: '$s secondes restantes',
      one: '$s seconde restante',
    );
    return '$_temp0';
  }

  @override
  String get gameReview => 'Les cartes';

  @override
  String get gameTomorrow => 'Nouvelle manche demain';

  @override
  String get gameContinue => 'Continuer';

  @override
  String gameShareHead(String game, String date) {
    return 'Astute · $game · $date';
  }

  @override
  String gameShareScore(int n, int of) {
    return '$n sur $of';
  }

  @override
  String gameCardsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes aujourd\'hui',
      one: '$n carte aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get gameAllRight => 'Tout juste.';

  @override
  String gamePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '$n point',
    );
    return '$_temp0';
  }

  @override
  String get gameSeeResult => 'Voir le résultat';

  @override
  String get gameNextCard => 'Suivant';

  @override
  String get spotOnce => 'Un choix par jour';

  @override
  String get spotGotIt => 'Tu as trouvé la fausse.';

  @override
  String get spotMissedIt => 'Pas celle-là : elle est vraie.';

  @override
  String get tfRules =>
      'Des affirmations sur lesquelles la plupart se trompent. Dis vrai ou faux, puis lis pourquoi. Ce défi mesure ton jugement : distinguer ce qui est vrai de ce qui semble seulement évident.';

  @override
  String get inOrderTitle => 'Dans l\'ordre';

  @override
  String get inOrderRules =>
      'Quatre moments tirés des cartes, sans leur année, à remettre dans l\'ordre où ils se sont produits. Ce défi mesure ton sens de la chronologie, première épreuve de toute explication : une cause précède son effet.';

  @override
  String get inOrderFirst => 'Touche le moment venu en premier.';

  @override
  String get inOrderNext => 'Maintenant celui venu ensuite.';

  @override
  String get inOrderReady => 'Tout est placé.';

  @override
  String get inOrderCheck => 'Vérifier l\'ordre';

  @override
  String inOrderPlaced(int n) {
    return 'En position $n';
  }

  @override
  String inOrderYours(int n) {
    return 'Ta position : $n';
  }

  @override
  String get inOrderPerfect => 'Tout est à sa place.';

  @override
  String get timeGap => 'une année manquante';

  @override
  String get whatYearTitle => 'Quelle année ?';

  @override
  String get whatYearRules =>
      'Trois moments, sans leur année. Règle l\'année de chacun : plus tu es près, plus tu marques, jusqu\'à dix points. Ce défi mesure ton sens du moment où les choses se sont passées.';

  @override
  String whatYearPoints(int n, int of) {
    return '$n points sur $of';
  }

  @override
  String get whatYearPerfect => 'Toutes les années pile.';

  @override
  String whatYearOffInAll(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ans d\'écart au total.',
      one: '$n an d\'écart au total.',
    );
    return '$_temp0';
  }

  @override
  String whatYearSaid(String guess, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Tu as dit $guess · $points points',
      one: 'Tu as dit $guess · $points point',
    );
    return '$_temp0';
  }

  @override
  String whatYearOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ans d\'écart',
      one: '$n an d\'écart',
    );
    return '$_temp0';
  }

  @override
  String whatYearEarlier(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ans plus tôt',
      one: '$n an plus tôt',
    );
    return '$_temp0';
  }

  @override
  String whatYearLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ans plus tard',
      one: '$n an plus tard',
    );
    return '$_temp0';
  }

  @override
  String get whatYearDial => 'Année';

  @override
  String get beforeAfterTitle => 'Avant ou après ?';

  @override
  String get beforeAfterRules =>
      'Six moments, l\'un après l\'autre. Dis si chacun s\'est produit avant ou après celui du dessus. Ce défi mesure ton sens de la succession.';

  @override
  String get beforeAfterBefore => 'Avant';

  @override
  String get beforeAfterAfter => 'Après';

  @override
  String beforeAfterAsk(String year) {
    return 'Avant ou après $year ?';
  }

  @override
  String beforeAfterSaidBefore(String year) {
    return 'Tu as dit : avant $year';
  }

  @override
  String beforeAfterSaidAfter(String year) {
    return 'Tu as dit : après $year';
  }

  @override
  String get beforeAfterStart => 'Le point de départ';

  @override
  String get beforeAfterPerfect => 'Pas une seule erreur.';

  @override
  String biggerPairsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n paires aujourd\'hui',
      one: '$n paire aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get sixtySkill => 'Intuition';

  @override
  String get spotSkill => 'Discernement';

  @override
  String get tfSkill => 'Jugement';

  @override
  String get biggerSkill => 'Proportion';

  @override
  String get closerSkill => 'Estimation';

  @override
  String get magnitudeSkill => 'Échelle';

  @override
  String get rangeSkill => 'Calibration';

  @override
  String get stakeSkill => 'Conviction';

  @override
  String get numberSkill => 'Précision';

  @override
  String get inOrderSkill => 'Chronologie';

  @override
  String get whatYearSkill => 'Datation';

  @override
  String get beforeAfterSkill => 'Séquence';

  @override
  String get sixtyAsks => 'Huit affirmations contre la montre.';

  @override
  String get spotAsks => 'Quatre affirmations, dont une fausse.';

  @override
  String get tfAsks => 'Des affirmations où presque tous se trompent.';

  @override
  String get biggerAsks => 'Deux chiffres. Lequel est le plus grand ?';

  @override
  String get closerAsks => 'Approche-toi d’un chiffre, pas à pas.';

  @override
  String get magnitudeAsks => 'Trouve la bonne puissance de dix.';

  @override
  String get rangeAsks => 'Une fourchette juste assez large.';

  @override
  String get stakeAsks => 'Mise des points selon ta certitude.';

  @override
  String get numberAsks => 'Engage-toi sur un seul chiffre.';

  @override
  String get inOrderAsks => 'Quatre moments, du plus ancien.';

  @override
  String get whatYearAsks => 'Situe un moment dans son année.';

  @override
  String get beforeAfterAsks => 'Chaque moment face au précédent.';

  @override
  String get challengeBest => 'Record';

  @override
  String get challengeToday => 'Aujourd’hui';

  @override
  String get challengeAccuracy => 'Justesse';

  @override
  String get challengeTime => 'Temps';

  @override
  String challengeSeconds(int s) {
    return '$s s';
  }

  @override
  String get challengePersonalBest => 'Record personnel';

  @override
  String challengeAboveChance(int n, int of) {
    return 'Au-dessus du hasard : en devinant, on en trouve en moyenne $n sur $of.';
  }

  @override
  String challengeAtChance(int n, int of) {
    return 'Au niveau du hasard : en devinant, on en trouve en moyenne $n sur $of.';
  }

  @override
  String challengeBelowChance(int n, int of) {
    return 'Sous le hasard : en devinant, on en trouve en moyenne $n sur $of.';
  }

  @override
  String sixtyUnanswered(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Le temps s\'est écoulé avec $n affirmations sans réponse.',
      one: 'Le temps s\'est écoulé avec une affirmation sans réponse.',
    );
    return '$_temp0';
  }

  @override
  String get challengeAgain => 'Recommencer';

  @override
  String get spotRules =>
      'Quatre affirmations : trois sont vraies et une est fausse. Trouve la fausse. Ce défi mesure ta capacité à distinguer une affirmation fondée d\'une affirmation qui sonne seulement juste.';

  @override
  String get spotAsk => 'Touche l\'affirmation que tu crois fausse.';

  @override
  String get biggerRules =>
      'Deux chiffres, chacun la réponse à la question d\'une carte. Touche celui que tu crois le plus grand. Ce défi mesure ton sens des proportions.';

  @override
  String get biggerAsk => 'Touche la carte dont la réponse est la plus grande.';

  @override
  String biggerRight(String big, String small) {
    return 'Bonne réponse : $big, c\'est plus que $small.';
  }

  @override
  String biggerWrong(String big, String small) {
    return 'Mauvaise réponse : $big, c\'est plus que $small.';
  }

  @override
  String get closerRules =>
      'Approche-toi d\'une proportion pas à pas : à chaque fois, dis si elle est au-dessus ou au-dessous du milieu de ce qui reste. Ce défi mesure ton sens de l\'estimation.';

  @override
  String closerDoneSteps(String said, int right, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: 'C\'est $said : $right étapes justes sur $steps.',
      one: 'C\'est $said : $right étape juste sur $steps.',
    );
    return '$_temp0';
  }

  @override
  String closerExactSteps(String said, int right, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: 'C\'est exactement $said : $right étapes justes sur $steps.',
      one: 'C\'est exactement $said : $right étape juste sur $steps.',
    );
    return '$_temp0';
  }

  @override
  String closerStepsRight(int right, int steps) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right étapes justes sur $steps.',
      one: '$right étape juste sur $steps.',
    );
    return '$_temp0';
  }

  @override
  String get magnitudeRules =>
      'Dix, mille ou un million ? Choisis la puissance de dix la plus proche de la réponse. Ce défi mesure ton sens des ordres de grandeur, qui compte plus que les chiffres exacts.';

  @override
  String get rangeRules =>
      'Fixe ton estimation, puis une fourchette autour : plus elle est étroite, plus elle rapporte si la réponse tombe dedans. Ce défi mesure ta calibration : savoir ce que tu sais.';

  @override
  String rangeOption(int w, int pts) {
    return '±$w · rapporte $pts';
  }

  @override
  String rangeIn(String said, int pts) {
    String _temp0 = intl.Intl.pluralLogic(
      pts,
      locale: localeName,
      other: 'C\'est $said : dans ta fourchette, +$pts points.',
      one: 'C\'est $said : dans ta fourchette, +$pts point.',
    );
    return '$_temp0';
  }

  @override
  String rangeOut(String said) {
    return 'C\'est $said : hors de ta fourchette.';
  }

  @override
  String stakeRules(int points) {
    return 'Choisis une réponse et mise des points dessus, sur $points par jour : si tu as raison, ta mise double ; sinon, tu la perds. Ce défi mesure ta conviction : miser sur ce que tu sais, et seulement là-dessus.';
  }

  @override
  String stakeWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Bonne réponse : tu gagnes $n points.',
      one: 'Bonne réponse : tu gagnes $n point.',
    );
    return '$_temp0';
  }

  @override
  String stakeLost(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mauvaise réponse : tu perds $n points.',
      one: 'Mauvaise réponse : tu perds $n point.',
    );
    return '$_temp0';
  }

  @override
  String get numberRules =>
      'Règle un seul chiffre avec les boutons et valide-le. Ce défi mesure ta précision : à quel point tu t\'approches quand tu dois t\'engager sur un nombre.';

  @override
  String tfRightIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Bonne réponse : c\'est vrai.',
      'other': 'Bonne réponse : c\'est faux.',
    });
    return '$_temp0';
  }

  @override
  String tfWrongIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Mauvaise réponse : c\'est vrai.',
      'other': 'Mauvaise réponse : c\'est faux.',
    });
    return '$_temp0';
  }

  @override
  String inOrderTold(int n, int of) {
    return '$n sur $of à la bonne place.';
  }

  @override
  String get whatYearYours => 'Ton année';

  @override
  String get whatYearExactly => 'L\'année exacte';

  @override
  String beforeAfterRight(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Bonne réponse : c\'était en $year, avant $above.',
      'other': 'Bonne réponse : c\'était en $year, après $above.',
    });
    return '$_temp0';
  }

  @override
  String beforeAfterWrong(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Mauvaise réponse : c\'était en $year, avant $above.',
      'other': 'Mauvaise réponse : c\'était en $year, après $above.',
    });
    return '$_temp0';
  }

  @override
  String get challengeAnswer => 'Réponse';

  @override
  String get challengeYouSaid => 'Tu as dit';

  @override
  String get challengePoints => 'Points';

  @override
  String get challengeThisRound => 'Cette manche';

  @override
  String get challengeLeftToday => 'Reste aujourd\'hui';

  @override
  String exploreSubjectLevel(String subject, int n) {
    return '$subject, niveau $n';
  }

  @override
  String exploreBecauseSaved(String question) {
    return 'Parce que tu as gardé « $question »';
  }

  @override
  String get todaySeeAgain => 'Revoir';

  @override
  String get todaySeeAgainHint =>
      'Les cartes du jour à nouveau, en grand, depuis la première';

  @override
  String get yourFiveFromToday => 'Tes cinq du jour';

  @override
  String get dayMomentTitle => 'Journée terminée.';

  @override
  String get dayMomentLater => 'Plus tard';

  @override
  String get yourDayCard => 'Ta journée';

  @override
  String get tuneTitle => 'Règle ton mélange';

  @override
  String get tuneEntryLine => 'Combien de chaque sujet, et quelles parties';

  @override
  String get tuneLearned =>
      'Déjà ajusté par les cartes que tu as aimées et celles que tu as jetées. Fais glisser pour le changer.';

  @override
  String get tuneFresh => 'Fais glisser un sujet pour en voir plus ou moins.';

  @override
  String get tuneHowMuch => 'Combien de chacun';

  @override
  String get tuneInsideLine =>
      'Les parties que tu as le plus aimées viennent d\'abord. Touche-en une pour la passer, maintiens-la pour voir dedans.';

  @override
  String get tuneSave => 'Enregistrer';

  @override
  String get tuneHoldHint =>
      'Maintiens un genre pour ouvrir les sujets qu’il contient';

  @override
  String get shareDayTitle => 'Partage ta journée';

  @override
  String get shareDayRead => 'Cinq cartes, lues';

  @override
  String get shareDayTurn => 'Cinq cartes par jour. À toi.';

  @override
  String shareDaySure(int n) {
    return 'sûr à $n %';
  }

  @override
  String get shareDayHeadline => 'Les cinq du jour';

  @override
  String get shareFormatCover => 'Couverture';

  @override
  String get shareFormatList => 'Liste';

  @override
  String get shareFormatStory => 'Story';

  @override
  String crowdGotRight(int n) {
    return '$n % des lecteurs ont trouvé';
  }

  @override
  String crowdGotWrong(int n) {
    return '$n % des lecteurs se sont trompés aussi';
  }

  @override
  String get challengeFriend => 'Défie un ami';

  @override
  String get challengeLine => 'Tu trouves celle-ci ?';

  @override
  String pathFree(int n) {
    return '$n offertes';
  }

  @override
  String pathMoreTitle(int n) {
    return 'Encore $n dans ce cours.';
  }

  @override
  String get pathMoreLine =>
      'Chaque cours en entier, de la carte la plus facile à la plus difficile, et une nouvelle série chaque semaine.';

  @override
  String get pathMoreGo => 'Lire tout le cours';

  @override
  String get paywallPathsTitle => 'Chaque cours, en entier.';

  @override
  String get paywallPathsMark => 'en entier.';

  @override
  String get paywallPathsLine =>
      'Ton premier cours est gratuit, en entier. Avec Astute+, tous.';

  @override
  String get widgetAskTitle =>
      'La première carte de demain, sur ton écran d\'accueil.';

  @override
  String get widgetAskLine =>
      'Une nouvelle carte chaque matin sans ouvrir l\'app, et ta série à côté.';

  @override
  String get widgetAskStepHold =>
      'Maintiens le doigt sur un espace vide de l\'écran d\'accueil.';

  @override
  String get widgetAskStepAppleAdd =>
      'Touche Modifier, puis Ajouter un widget.';

  @override
  String get widgetAskStepApplePick =>
      'Cherche Astute, choisis une taille et touche Ajouter un widget.';

  @override
  String get widgetAskStepAndroidAdd => 'Touche Widgets.';

  @override
  String get widgetAskStepAndroidPick =>
      'Cherche Astute, puis maintiens un widget et fais-le glisser à sa place.';

  @override
  String get widgetAskLockScreen =>
      'Aussi sur l\'écran verrouillé : maintiens le doigt dessus, puis touche Personnaliser.';

  @override
  String get widgetAskPin => 'Ajouter à l\'écran d\'accueil';

  @override
  String get widgetAskGotIt => 'Compris';

  @override
  String get widgetAskNotNow => 'Pas maintenant';

  @override
  String pathCardOf(int n, int total) {
    return 'Carte $n sur $total';
  }

  @override
  String get pathDoorNext => 'Suite du cours';

  @override
  String get shareSendCard => 'Envoyer la carte';

  @override
  String get shareAsImage => 'En image';

  @override
  String get shareCopyLink => 'Copier le lien';

  @override
  String get shareTargetMessages => 'Messages';

  @override
  String get shareCopied => 'Copié';

  @override
  String get shareAnswerNote =>
      'Ton ami voit d\'abord la question. La réponse est à un geste, sur la page de la carte.';

  @override
  String get shareWhichSide => 'Tu es de quel côté ?';

  @override
  String get rereadRight => 'La première fois, tu avais juste.';

  @override
  String get rereadWrong => 'La première fois, tu t\'étais trompé.';

  @override
  String betsDayShareLine(int off) {
    String _temp0 = intl.Intl.pluralLogic(
      off,
      locale: localeName,
      other: '$off points d\'écart',
      one: '1 point d\'écart',
      zero: 'dans le mille',
    );
    return 'Le pari du jour sur Astute : $_temp0. Tu fais mieux ?';
  }

  @override
  String get playTheCard => 'Jouer la carte';

  @override
  String get openTheCard => 'Ouvrir la carte';

  @override
  String get perkPathsTitle => 'Chaque cours, en entier';

  @override
  String get perkPathsLine =>
      'Ton premier cours est gratuit, en entier. Avec Astute+, tous.';

  @override
  String get journeyStrongest => 'Point fort';

  @override
  String get journeyMostMissed => 'Le plus manqué';

  @override
  String journeyRightShare(String pct) {
    return '$pct de réussite';
  }

  @override
  String get journeyChangedMind => 'Tu as changé d\'avis';

  @override
  String get journeyNewToYou => 'Nouveau pour toi';

  @override
  String journeyReactedOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'sur $n cartes qui le demandaient',
      one: 'sur $n carte qui le demandait',
    );
    return '$_temp0';
  }

  @override
  String journeyKnewAlready(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n que tu savais déjà',
      one: '$n que tu savais déjà',
    );
    return '$_temp0';
  }

  @override
  String get storyLabTitle => 'Ton voyage, comme une histoire';

  @override
  String get storyLabNote =>
      'Nouvelle version · à l\'essai, TestFlight seulement';

  @override
  String get storyChapterWeek => 'Cette semaine';

  @override
  String get storyChapterWhere => 'Où tu en es';

  @override
  String get storyChapterReason => 'Comment tu raisonnes';

  @override
  String get storyChapterPractice => 'Entraîne-toi';

  @override
  String get storyChapterStory => 'Ton histoire';

  @override
  String get journeyChapterKnow => 'Ce que tu sais';

  @override
  String get journeyChapterHabits => 'Tes habitudes';

  @override
  String get journeyChapterCoach => 'Une note sur toi';

  @override
  String get coachTeaser =>
      'Ta façon de raisonner cette semaine, écrite par l’IA quand tu le demandes : ce qui a marché, le piège à surveiller, quoi essayer ensuite.';

  @override
  String get coachRead => 'Lire le mot de la semaine';

  @override
  String storyHeadlineSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Dans tes réponses données avec assurance, tu avais raison $n fois sur 10.',
      one:
          'Dans tes réponses données avec assurance, tu avais raison $n fois sur 10.',
    );
    return '$_temp0';
  }

  @override
  String get storyBetter => 'Mieux que la semaine dernière.';

  @override
  String get storyWorse => 'Un peu moins que la semaine dernière.';

  @override
  String storyHeadlineStreak(int n) {
    return '$n jours d\'affilée. Garde le fil.';
  }

  @override
  String storyHeadlineStrong(String subject, String pct) {
    return 'En $subject, tu as raison $pct du temps.';
  }

  @override
  String storyHeadlineRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes lues. Le voyage commence ici.',
      one: 'Une carte lue. Le voyage commence ici.',
      zero: 'Ta première carte t\'attend.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadWeek(int n, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes lues',
      one: 'Une carte lue',
    );
    String _temp1 = intl.Intl.pluralLogic(
      week,
      locale: localeName,
      other: '$week cette semaine.',
      one: 'une cette semaine.',
      zero: 'aucune encore cette semaine.',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String storyHeadlineReadAllWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes lues, toutes cette semaine.',
      one: 'Une carte lue pour l\'instant.',
    );
    return '$_temp0';
  }

  @override
  String storySaidRight(String sure, String right) {
    return 'Ton assurance : $sure. Tu as raison $right du temps.';
  }

  @override
  String storySaidRightToGo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Encore $n réponses avec ton degré de certitude, et c\'est mesuré.',
      one: 'Encore une réponse avec ton degré de certitude, et c\'est mesuré.',
    );
    return '$_temp0';
  }

  @override
  String storyOverconfident(String subject, int points) {
    return 'Là où tu te fies trop : $subject, de $points points.';
  }

  @override
  String get storyUnlock => 'Le voir avec Astute+';

  @override
  String storyPracticeMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Les $n que tu as ratées avec assurance',
      one: 'Celle que tu as ratée avec assurance',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeChanged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Les $n qui t\'ont fait changer d\'avis',
      one: 'La carte qui t\'a fait changer d\'avis',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeBlind(String subject) {
    return '5 nouvelles cartes en $subject';
  }

  @override
  String get storyPracticeNone =>
      'Rien à travailler pour l\'instant : réponds à quelques cartes et ça viendra.';

  @override
  String get storyFirstCard => 'Première carte';

  @override
  String storyReached(String level) {
    return 'Atteint : $level';
  }

  @override
  String storyBestStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Meilleure série : $n jours',
      one: 'Meilleure série : $n jour',
    );
    return '$_temp0';
  }

  @override
  String storyCardsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes lues',
      one: '$n carte lue',
    );
    return '$_temp0';
  }

  @override
  String get storyToday => 'Aujourd\'hui';

  @override
  String get storySeePath => 'Voir le chemin';

  @override
  String exploreFreshCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nouvelles cartes en haut',
      one: '$n nouvelle carte en haut',
    );
    return '$_temp0';
  }

  @override
  String get exploreUpToDate => 'Tu es à jour : rien de neuf pour l\'instant.';

  @override
  String get deeperTitle => 'Approfondir';

  @override
  String get deeperSimple => 'Explique-le simplement';

  @override
  String get deeperWhy => 'Pourquoi ça compte';

  @override
  String get deeperSides => 'Les deux côtés';

  @override
  String get deeperExample => 'Un exemple du quotidien';

  @override
  String get deeperQuiz => 'Teste-moi sur un cas nouveau';

  @override
  String get deeperQuizRight => 'Juste.';

  @override
  String get deeperQuizWrong => 'Pas tout à fait.';

  @override
  String get mathsDailySolve => 'Résous-le';

  @override
  String get mathsDailySolved => 'Résolu';

  @override
  String get mathsDailyMissed => 'Pas cette fois';

  @override
  String get mathsDailyTomorrow => 'Un nouveau demain';

  @override
  String get mathsDailyAnother => 'Un autre comme celui-ci';

  @override
  String goalShelf(String goal) {
    return 'Utile pour : $goal';
  }

  @override
  String get goalDecide => 'Décisions du quotidien';

  @override
  String get goalPeople => 'Les gens';

  @override
  String get goalBusiness => 'Travail et affaires';

  @override
  String get goalMoney => 'Argent et achats';

  @override
  String get goalHealth => 'Santé';

  @override
  String get goalDecideLine =>
      'Choix, risques et probabilités, sans se fier à l’instinct.';

  @override
  String get goalNews => 'Actu et réseaux sociaux';

  @override
  String get goalNewsLine =>
      'Titres, statistiques et posts : ce qui tient la route.';

  @override
  String get goalPeopleLine =>
      'Qui veut te convaincre, et comment te faire comprendre.';

  @override
  String get goalBusinessLine =>
      'Négociations, incitations et les chiffres derrière une idée.';

  @override
  String get goalMoneyLine =>
      'Prix, offres, intérêts : les pièges d’une affaire.';

  @override
  String get goalHealthLine =>
      'Régimes, remèdes et études : ce que disent les preuves.';

  @override
  String mathsDailyStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours d\'affilée',
      one: '$n jour d\'affilée',
    );
    return '$_temp0';
  }

  @override
  String get deeperYourTake => 'Ton idée, analysée';

  @override
  String get deeperYourTakeHint => 'Écris ce que tu en penses…';

  @override
  String get deeperAnalyse => 'Analyser';

  @override
  String get deeperAsk => 'Pose une question sur cette carte';

  @override
  String get deeperAskHint => 'Ta question…';

  @override
  String get deeperSend => 'Demander';

  @override
  String get deeperSource => 'Source';

  @override
  String get deeperOpenSource => 'Ouvrir l\'original';

  @override
  String get deeperAiNote => 'Répondu par une IA : elle peut se tromper.';

  @override
  String get deeperBusy => 'Je réfléchis…';

  @override
  String get deeperTomorrow => 'Assez pour aujourd\'hui : demain, la suite.';

  @override
  String get deeperTryAgain =>
      'Ça n\'est pas arrivé. Réessaie dans un instant.';

  @override
  String get deeperUnavailable =>
      'Indisponible pour le moment. Réessaie plus tard.';

  @override
  String get deeperPaused =>
      'Les réponses sont en pause pour aujourd\'hui. Elles reviennent demain.';

  @override
  String newsOutlets(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n médias',
      one: '$n média',
    );
    return '$_temp0';
  }

  @override
  String newsHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il y a $n h',
      zero: 'À l\'instant',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il y a $n jours',
      one: 'Hier',
    );
    return '$_temp0';
  }

  @override
  String get newsWorld => 'Monde';

  @override
  String get newsKeyPoints => 'L\'essentiel';

  @override
  String get newsBehind => 'Derrière l\'info';

  @override
  String get newsMeansForYou => 'Ce que ça change pour toi';

  @override
  String get newsMeans => 'Ce que ça signifie';

  @override
  String get newsHappenedBefore => 'C’est déjà arrivé';

  @override
  String get newsSources => 'Sources';

  @override
  String get newsMadeFrom =>
      'Écrit par Astute à partir de ces articles, et vérifié sur eux.';

  @override
  String get newsWhyItMatters => 'Pourquoi c’est important';

  @override
  String get deeperDeclined => 'À celle-ci, elle ne peut pas répondre.';

  @override
  String get deeperPlusOnly => 'Avec Astute+';

  @override
  String get deeperSimpleLead =>
      'L\'idée de la carte, comme tu l\'expliquerais à un enfant curieux de dix ans.';

  @override
  String get deeperSidesLead =>
      'Les meilleurs arguments de chaque côté, et ce qui trancherait la question.';

  @override
  String get deeperExampleLead =>
      'Un moment d\'une journée ordinaire où cette idée apparaît.';

  @override
  String get deeperQuizLead =>
      'Un cas que la carte ne cite pas : une question, trois réponses.';

  @override
  String get deeperYourTakeLead =>
      'Ce qui tient dans ton raisonnement, où il dérape, et une question pour le mettre à l\'épreuve.';

  @override
  String get deeperAskLead =>
      'Tout ce que la carte t\'a donné envie de demander.';

  @override
  String get deeperSideA => 'Un côté';

  @override
  String get deeperSideB => 'L\'autre côté';

  @override
  String get deeperVersus => 'VS';

  @override
  String get deeperRetry => 'Réessayer';

  @override
  String get deeperSimpleGo => 'Explique-le-moi';

  @override
  String get deeperSidesGo => 'Montre-moi les deux côtés';

  @override
  String get deeperExampleGo => 'Donne-moi un exemple';

  @override
  String get deeperQuizGo => 'Teste-moi';

  @override
  String get bookOfTheWeek => 'Livre de la semaine';

  @override
  String bookIdeas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n idées',
      one: '$n idée',
    );
    return '$_temp0';
  }

  @override
  String bookMoreTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Encore $n idées de ce livre',
      one: 'Encore une idée de ce livre',
    );
    return '$_temp0';
  }

  @override
  String get bookMoreLine =>
      'Le livre entier avec Astute+, et chaque semaine de nouveaux livres offerts.';

  @override
  String get bookMoreGo => 'Lire tout le livre';

  @override
  String bookMinutes(int n) {
    return '$n min';
  }

  @override
  String get bookStart => 'Commencer la lecture';

  @override
  String get bookContinue => 'Continuer';

  @override
  String get bookAgain => 'Relire';

  @override
  String get bookTheIdeas => 'Les idées';

  @override
  String get bookRecommendedBy => 'Recommandé par';

  @override
  String get bookFreeThisWeek => 'Gratuit cette semaine';

  @override
  String get booksSeeAll => 'Tout voir';

  @override
  String get booksLibraryTitle => 'Tous les livres';

  @override
  String get bookDoneTitle => 'Livre terminé';

  @override
  String bookDoneLine(int ideas, int minutes) {
    return '$ideas grandes idées, en $minutes minutes.';
  }

  @override
  String bookDoneCount(int count) {
    return 'Livres terminés : $count';
  }

  @override
  String get bookDoneNext => 'Livre suivant';

  @override
  String get bookDoneGo => 'L\'ouvrir';

  @override
  String bookRetold(String title, String author) {
    return 'Les idées de $title, de $author, racontées avec les mots d\'Astute. Pour le livre entier, cherche-le en librairie.';
  }

  @override
  String get foundersTitle => 'Ce que lisent les fondateurs';

  @override
  String founderBookCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n livres',
      one: '$n livre',
    );
    return '$_temp0';
  }

  @override
  String get founderTheirBooks => 'Les livres recommandés';

  @override
  String founderRole(String id, String role) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'bill_gates': 'Cofondateur de Microsoft',
      'warren_buffett': 'L’investisseur qui a bâti Berkshire Hathaway',
      'mark_zuckerberg': 'Fondateur de Facebook',
      'charlie_munger': 'Associé de Warren Buffett chez Berkshire Hathaway',
      'marc_andreessen': 'Cofondateur de Netscape et d’Andreessen Horowitz',
      'tobi_lutke': 'Fondateur de Shopify',
      'naval_ravikant': 'Cofondateur d’AngelList',
      'other': '$role',
    });
    return '$_temp0';
  }

  @override
  String founderWhere(String id, String where) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'gates_summer': 'GatesNotes, ses livres pour l’été',
      'berkshire_meeting': 'l’assemblée annuelle de Berkshire Hathaway',
      'berkshire_letter': 'sa lettre aux actionnaires de Berkshire Hathaway',
      'year_of_books': 'A Year of Books, sur Facebook',
      'publisher_praise': 'son éloge du livre, chez l’éditeur',
      'ferriss_five':
          'The Tim Ferriss Show, parmi les cinq meilleurs livres qu’il ait lus',
      'other': '$where',
    });
    return '$_temp0';
  }

  @override
  String founderAbout(String name) {
    return 'Ce sont des livres que $name a recommandés en public, avec les mots cités et l’endroit où ils ont été dits. $name n’a aucun lien avec Astute.';
  }

  @override
  String founderPhoto(String author, String licence) {
    return 'Photo : $author, $licence, Wikimedia Commons, recadrée';
  }

  @override
  String founderAlso(String names) {
    return 'Également recommandé par $names';
  }

  @override
  String get firstCardTitle => 'Ta première carte';

  @override
  String get firstCardSwipeOn => 'Glisse pour continuer';

  @override
  String get trialOfferTitle => 'Essaie tout Astute+.';

  @override
  String get trialOfferMark => 'Astute+.';

  @override
  String get trialOfferLine =>
      'Les cinq cartes du jour t’attendent de toute façon.';

  @override
  String get trialStepToday => 'Aujourd’hui';

  @override
  String get trialStepTodayLine => 'Tout Astute+ s’ouvre. Tu ne paies rien.';

  @override
  String trialStepDay(int day) {
    return 'Jour $day';
  }

  @override
  String trialStepReminderLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'On t’envoie une notification : plus que $days jours.',
      one: 'On t’envoie une notification : plus qu’un jour.',
    );
    return '$_temp0';
  }

  @override
  String get trialStepChargeLine =>
      'Se renouvelle chaque année. Annule au moins 24 heures avant et tu ne paies rien.';

  @override
  String get trialOfferStart => 'Commencer l’essai';

  @override
  String get trialOfferFree => 'Continuer gratuitement';

  @override
  String get paywallStepFree => 'Tout est gratuit';

  @override
  String get paywallStepRemind => 'On te le rappelle';

  @override
  String get paywallChargedToday => 'Débité aujourd’hui · Annule quand tu veux';

  @override
  String paywallGoalTitle(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'Pour qui veut mieux décider.',
      'money': 'Pour qui ne se fait pas avoir sur l’argent.',
      'people': 'Pour qui veut comprendre les gens.',
      'news': 'Pour qui ne mord pas aux gros titres.',
      'health': 'Pour qui veut des preuves sur la santé.',
      'business': 'Pour qui veut y voir clair au travail.',
      'other': 'Pour qui veut y voir clair.',
    });
    return '$_temp0';
  }

  @override
  String paywallGoalMark(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'décider.',
      'money': 'l’argent.',
      'people': 'gens.',
      'news': 'titres.',
      'health': 'santé.',
      'business': 'travail.',
      'other': 'clair.',
    });
    return '$_temp0';
  }

  @override
  String paywallMadeLine(String subjects) {
    return 'Cinq cartes par jour en $subjects, à ton niveau. Celles que tu rates reviennent jusqu’à ce qu’elles restent. Et tu te vois changer, semaine après semaine.';
  }

  @override
  String subjectsTwo(String a, String b) {
    return '$a et $b';
  }

  @override
  String subjectsThree(String a, String b, String c) {
    return '$a, $b et $c';
  }

  @override
  String get firstWeekTitle => 'Ta première semaine';

  @override
  String get firstMonthTitle => 'Ton premier mois';

  @override
  String firstOfferDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours de lecture',
      one: 'Un jour de lecture',
    );
    return '$_temp0';
  }

  @override
  String get firstWeekBest => 'La meilleure carte de la semaine';

  @override
  String get firstMonthBest => 'La meilleure carte du mois';

  @override
  String firstOfferBestWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'said': 'Tu l’as racontée à quelqu’un.',
      'liked': 'Tu l’as aimée.',
      'saved': 'Tu l’as enregistrée.',
      'changed': 'Elle t’a fait changer d’avis.',
      'right': 'Tu as eu juste.',
      'other': 'Tu l’as gardée.',
    });
    return '$_temp0';
  }

  @override
  String firstOfferTrialTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+, gratuit pendant $days jours',
      one: 'Astute+, gratuit pendant un jour',
    );
    return '$_temp0';
  }

  @override
  String get firstOfferPlusLine =>
      'Chaque jour, les cinq cartes choisies pour toi, tous les cours et des livres en 15 minutes.';

  @override
  String get firstOfferNotNow => 'Pas maintenant';

  @override
  String get listenEntry => 'Écoute les cinq du jour';

  @override
  String get listenEntryShort => 'Écouter';

  @override
  String get listenTitle => 'Les cinq du jour';

  @override
  String get listenQuestion => 'Question';

  @override
  String get listenThink => 'Réfléchis…';

  @override
  String get listenAnswer => 'Réponse';

  @override
  String get listenPreparing => 'La voix se prépare…';

  @override
  String get listenWaiting => 'La carte suivante arrive…';

  @override
  String get listenFreeNote =>
      'La première carte est gratuite ; les autres, avec Astute+.';

  @override
  String get listenOfferTitle => 'Les autres cartes du jour, lues pour toi';

  @override
  String get listenOfferLine =>
      'Avec Astute+, tu écoutes les cinq chaque jour, même écran verrouillé.';

  @override
  String get listenNothing => 'Rien à écouter sur cette carte';

  @override
  String get listenCardUnavailable => 'Indisponible pour l\'instant';

  @override
  String get listenUnavailable =>
      'L\'écoute n\'est pas disponible pour l\'instant. Réessaie plus tard.';

  @override
  String get listenTomorrow =>
      'C\'est tout pour l\'écoute aujourd\'hui : demain, la suite.';

  @override
  String get listenDone => 'Toutes les cartes du jour, écoutées.';

  @override
  String get listenAgain => 'Réécouter';

  @override
  String get listenNextCard => 'Carte suivante';

  @override
  String summaryReadIn(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Lire en $minutes minutes',
      one: 'Lire en 1 minute',
    );
    return '$_temp0';
  }

  @override
  String get summaryContinue => 'Reprendre la lecture';

  @override
  String get summaryAgain => 'Relire';

  @override
  String summaryPartOf(int part, int of) {
    return 'Partie $part sur $of';
  }

  @override
  String summaryMinutesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'encore $n min',
      one: 'encore 1 min',
    );
    return '$_temp0';
  }

  @override
  String summaryListenFor(int minutes) {
    return 'Écouter · $minutes min';
  }

  @override
  String get summaryPause => 'Pause';

  @override
  String get summaryResume => 'Reprendre l\'écoute';

  @override
  String get summaryFreeNote =>
      'La première partie est gratuite ; la suite avec Astute+.';

  @override
  String get summaryTitle => 'Le résumé';

  @override
  String get summaryNowPlaying => 'En cours d\'écoute';

  @override
  String get summaryNextPart => 'Partie suivante';

  @override
  String get summaryFinish => 'Terminer';

  @override
  String get summaryContents => 'Sommaire';

  @override
  String summaryDoneTitle(String title) {
    return 'Tu as lu $title';
  }

  @override
  String get summaryDoneLine =>
      'Les cartes du livre sont là pour que ses idées restent.';

  @override
  String get summaryToCards => 'Les idées en cartes';

  @override
  String get summaryBackToBook => 'Retour au livre';

  @override
  String get summaryGateTitle => 'La suite de ce résumé est avec Astute+';

  @override
  String summaryGateLine(int parts) {
    return 'Les $parts parties, à lire et à écouter, pour chaque livre. Les livres de la semaine sont gratuits pour tous.';
  }

  @override
  String get summaryNeedsNetwork => 'Ce résumé a besoin d\'internet une fois.';

  @override
  String get bookAudioBack => 'Reculer de 15 secondes';

  @override
  String get bookAudioWaiting => 'La partie suivante arrive…';

  @override
  String get bookAudioDone => 'Écouté jusqu\'au bout.';

  @override
  String get bookAudioOfferTitle => 'Écoute la suite du livre';

  @override
  String get bookAudioOfferLine =>
      'Avec Astute+, chaque résumé t\'est lu en entier, même écran verrouillé.';

  @override
  String get bookAudioStop => 'Arrêter l\'écoute';

  @override
  String get bookAudioOpen => 'Ouvrir le lecteur';

  @override
  String get inviteSection => 'Amis';

  @override
  String get inviteRow => 'Inviter un ami';

  @override
  String get inviteRowLine => 'Une semaine d’Astute+ pour vous deux';

  @override
  String get inviteCodeRow => 'Tu as un code ?';

  @override
  String get inviteCodeAccepted => 'Code accepté';

  @override
  String get inviteCodeAcceptedLine =>
      'Ta semaine commence quand tu finis ta première journée';

  @override
  String get inviteSheetLine =>
      'Envoie ton code à un ami. Quand il finit sa première journée, les cinq cartes, vous avez chacun une semaine d’Astute+.';

  @override
  String get inviteYourCode => 'Ton code';

  @override
  String get inviteCopy => 'Copier';

  @override
  String get inviteSend => 'Envoyer l’invitation';

  @override
  String inviteRules(int cap) {
    return 'Valable pour un nouveau compte qui n’a jamais eu Astute+. Tu reçois jusqu’à $cap semaines par an.';
  }

  @override
  String inviteWeeksSoFar(int n, int cap) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n semaines sur $cap cette année',
      one: '$n semaine sur $cap cette année',
    );
    return '$_temp0';
  }

  @override
  String inviteCapped(int cap) {
    return 'Tu as eu les $cap semaines de cette année. Tes amis reçoivent quand même la leur.';
  }

  @override
  String inviteMessage(String code, String link) {
    return 'Je t’invite sur Astute : cinq cartes par jour pour garder l’esprit vif. Avec mon code $code, dès que tu finis ta première journée, on a chacun une semaine d’Astute+.\n$link';
  }

  @override
  String inviteMessageCapped(String code, String link) {
    return 'Je t’invite sur Astute : cinq cartes par jour pour garder l’esprit vif. Avec mon code $code, dès que tu finis ta première journée, tu as une semaine d’Astute+ offerte.\n$link';
  }

  @override
  String get inviteCodeTitle => 'Le code d’un ami';

  @override
  String get inviteCodeLine =>
      'Tape le code qu’un ami t’a envoyé. Quand tu finis ta première journée, vous avez chacun une semaine d’Astute+.';

  @override
  String get inviteCodeUse => 'Utiliser le code';

  @override
  String get inviteCodeWaitingLine =>
      'Finis ta première journée, les cinq cartes : alors la semaine d’Astute+ commence, pour toi et pour l’ami qui t’a invité.';

  @override
  String get inviteRefusedUnknown =>
      'Ce code n’existe pas. Vérifie les caractères et réessaie.';

  @override
  String get inviteRefusedOwn => 'C’est ton propre code : envoie-le à un ami.';

  @override
  String get inviteRefusedUsed => 'Tu as déjà utilisé le code d’un ami.';

  @override
  String get inviteRefusedLate =>
      'Les codes sont pour les nouveaux comptes, pendant leur première semaine.';

  @override
  String get inviteRefusedPlus =>
      'Les codes sont pour les comptes qui n’ont jamais eu Astute+.';

  @override
  String get inviteSuccessTitle => 'Une semaine d’Astute+, offerte.';

  @override
  String get inviteSuccessPlan => 'Astute+ · une semaine';

  @override
  String inviteSuccessUntil(String date) {
    return 'Jusqu’au $date';
  }

  @override
  String get inviteSuccessFoot =>
      'Rien à payer, rien à résilier : ensuite tu reviens au forfait gratuit.';

  @override
  String inviteEarned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n amis ont fini leur première journée : $n semaines d’Astute+ pour toi.',
      one:
          'Un ami a fini sa première journée : une semaine d’Astute+ pour toi.',
    );
    return '$_temp0';
  }

  @override
  String get firstDayTitle => 'Ta première journée est terminée';

  @override
  String firstDayRight(int right, int total) {
    return 'Tu as vu juste $right fois sur $total.';
  }

  @override
  String get firstDayRemind => 'Rappelle-moi demain';

  @override
  String firstDayReminded(String time) {
    return 'On te le rappellera demain à $time.';
  }

  @override
  String firstDaySureEven(int sure, int right, int total) {
    return 'Tu étais sûr à $sure %, et tu as vu juste $right fois sur $total : presque à égalité.';
  }

  @override
  String firstDaySureUnder(int sure, int right, int total) {
    return 'Tu étais sûr à $sure %, et tu as vu juste $right fois sur $total : tu en sais plus que tu ne crois.';
  }

  @override
  String firstDaySureOver(int sure, int right, int total) {
    return 'Tu étais sûr à $sure %, et tu as vu juste $right fois sur $total. Dans quelques jours, tu verras ce que vaut ton « c’est sûr ».';
  }

  @override
  String get firstDayOpensTomorrow => 'demain';

  @override
  String get firstDaySeeYou => 'À demain';

  @override
  String get earlyReadingTag => 'Première lecture';

  @override
  String earlyReadingAll(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fois, et tu avais raison chaque fois',
      two: 'deux fois, et tu avais raison les deux fois',
      one: 'une fois, et tu avais raison',
    );
    return 'Pour l’instant : tu as dit $level % $_temp0.';
  }

  @override
  String earlyReadingNone(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fois, et tu avais tort chaque fois',
      two: 'deux fois, et tu avais tort les deux fois',
      one: 'une fois, et tu avais tort',
    );
    return 'Pour l’instant : tu as dit $level % $_temp0.';
  }

  @override
  String earlyReadingSome(int level, int n, int right) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n fois',
      two: 'deux fois',
    );
    String _temp1 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right fois',
      two: 'deux fois',
      one: 'une fois',
    );
    return 'Pour l’instant : tu as dit $level % $_temp0, et tu avais raison $_temp1.';
  }

  @override
  String get journeyClearEyebrow => 'Cette semaine, en clair';

  @override
  String journeyClearBlind(String subject) {
    return 'Ton angle mort : $subject';
  }

  @override
  String journeyClearStrong(String subject) {
    return 'Ton point fort : $subject';
  }

  @override
  String journeyClearShare(String pct, int n) {
    return '$pct de réussite sur tes $n dernières réponses dans ce sujet.';
  }

  @override
  String journeyClearMemoryDays(int days, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      two: 'deux jours',
      one: 'un jour',
    );
    return 'Après $_temp0, tu te souviens encore de $right sur $of.';
  }

  @override
  String journeyClearMemoryWeeks(int weeks, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semaines',
      one: 'une semaine',
    );
    return 'Après $_temp0, tu te souviens encore de $right sur $of.';
  }

  @override
  String get journeyClearBlindNotYet =>
      'Six réponses dans deux sujets, et ici apparaît celui où tu te trompes le plus.';

  @override
  String get journeyClearStrongNotYet =>
      'Six réponses dans un sujet, et ici apparaît celui où tu es le plus fort.';

  @override
  String journeyClearSureNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Encore $n réponses avec ton degré de certitude, et une première lecture apparaît ici.',
      one: 'Encore une réponse avec ton degré de certitude, et une première lecture apparaît ici.',
    );
    return '$_temp0';
  }

  @override
  String get journeyClearMemoryNotYet =>
      'Les cartes reviennent après 2, 7 et 21 jours : ici, tu verras combien tu t’en rappelles encore.';

  @override
  String get journeyPreviewDoor =>
      'Chaque semaine, un chiffre différent. Astute+ ouvre le reste.';

  @override
  String weekSheetOf(String date) {
    return 'La semaine du $date';
  }

  @override
  String weekSheetRightValue(int right, int n) {
    return '$right sur $n';
  }

  @override
  String get weekSheetRightLabel => 'Bonnes réponses';

  @override
  String weekSheetAcross(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'sur $n réponses',
      one: 'sur $n réponse',
    );
    return '$_temp0';
  }

  @override
  String get weekSheetOverLabel => 'Là où tu te fies trop';

  @override
  String get weekSheetMemoryLabel => 'Ce dont tu te souviens encore';

  @override
  String get weekSheetAccount => 'Garde ta semaine sur tous tes téléphones';

  @override
  String giftTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ est à toi pour $days jours.',
      one: 'Astute+ est à toi pour un jour.',
    );
    return '$_temp0';
  }

  @override
  String get giftMark => 'à toi';

  @override
  String get giftLine => 'Sans carte bancaire, rien à résilier.';

  @override
  String get giftStepEndLine =>
      'Retour au forfait gratuit. Rien n’est prélevé.';

  @override
  String get giftStart => 'Commencer à lire';

  @override
  String giftEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ est à toi encore $days jours.',
      one: 'Dernier jour d’Astute+.',
    );
    return '$_temp0';
  }

  @override
  String giftPlanUntil(String date) {
    return 'Astute+ · offert jusqu’au $date';
  }

  @override
  String get giftEndEyebrow => 'Ton cadeau est terminé';

  @override
  String giftEndTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tes $days jours avec Astute+.',
      one: 'Ta journée avec Astute+.',
    );
    return '$_temp0';
  }

  @override
  String get giftEndDaysLabel => 'jours lus';

  @override
  String giftEndBackRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ratées, puis réussies',
      one: 'ratée, puis réussie',
    );
    return '$_temp0';
  }

  @override
  String get giftLossTitle => 'Dès aujourd’hui, en forfait gratuit';

  @override
  String giftLossRandom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de tes cinq cartes arrivent au hasard.',
      one: 'Une de tes cinq cartes arrive au hasard.',
    );
    return '$_temp0';
  }

  @override
  String get giftLossMisses =>
      'Celles que tu rates ne reviennent plus dans tes cinq : elles t’attendent dans Explorer.';

  @override
  String get giftLossAsk => 'L’assistant sur chaque carte reste avec Astute+.';

  @override
  String get giftKeep => 'Garder Astute+';

  @override
  String sixthRandomToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Aujourd’hui, $n de tes cinq sont arrivées au hasard.',
      one: 'Aujourd’hui, une de tes cinq est arrivée au hasard.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTodayPlus =>
      'Avec Astute+, les cinq auraient été choisies pour toi.';

  @override
  String sixthRandomTomorrow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Demain, $n de tes cinq arriveront au hasard.',
      one: 'Demain, une de tes cinq arrivera au hasard.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTomorrowPlus =>
      'Avec Astute+, les cinq choisies pour toi : de ton mix, à ton niveau.';

  @override
  String sixthSureWrong(String sure) {
    return 'Aujourd’hui, tu en as raté une dont tu étais sûr à $sure.';
  }

  @override
  String get sixthSureWrongPlus => 'Avec Astute+, elle revient dans tes cinq.';

  @override
  String sixthMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n cartes que tu avais ratées sont revenues : elles t’attendent dans Explorer.',
      one: 'Une carte que tu avais ratée est revenue : elle t’attend dans Explorer.',
    );
    return '$_temp0';
  }

  @override
  String get sixthMissesPlus =>
      'Avec Astute+, celles que tu rates reviennent dans tes cinq, une par jour.';

  @override
  String sixthLevel(String subject, int right, int of) {
    return 'En $subject, tu as juste $right fois sur $of.';
  }

  @override
  String sixthLevelPlus(String subject) {
    return 'Avec Astute+, tes cartes en $subject monteraient d’un niveau.';
  }

  @override
  String get paywallScience =>
      'La calibration se mesure et s’entraîne grâce aux retours. Astute mesure la tienne.';

  @override
  String get paywallScienceSource =>
      'Recherche sur la prévision : Tetlock, Mellers';

  @override
  String get paywallWarnBefore =>
      'On te prévient deux jours avant le prélèvement';

  @override
  String get plusInTheAppAndroid =>
      'Astute+ est dans l’app : télécharge Astute sur Android pour commencer ton essai gratuit. Elle arrive bientôt sur iPhone.';

  @override
  String get exploreCapTitle => 'Pour aujourd’hui, Explorer s’arrête ici.';

  @override
  String exploreCapLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tu as lu $n cartes en plus de tes cinq. D’autres demain.',
      one: 'Tu as lu une carte en plus de tes cinq. D’autres demain.',
    );
    return '$_temp0';
  }

  @override
  String get exploreCapPlus => 'Avec Astute+, Explorer n’a pas de fin.';

  @override
  String todayLineSure(int right, int asked, int sure) {
    return 'Hier, $right sur $asked, et tu étais sûr à $sure %.';
  }

  @override
  String todayLineRight(int right, int asked) {
    return 'Hier, $right sur $asked.';
  }

  @override
  String get todayLineRead => 'Hier, tu as lu les cinq.';

  @override
  String todayLineFirstSubject(String subject) {
    return 'Aujourd’hui, une première carte : $subject.';
  }

  @override
  String freezeSavedLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Tu as sauté $days jours : ta série est sauve.',
      one: 'Tu as sauté hier : ta série est sauve.',
    );
    return '$_temp0';
  }

  @override
  String freezeCoversLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Un jour sauté, ta série tient : tu as $n jokers.',
      one: 'Un jour sauté, ta série tient : tu as 1 joker.',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentEyebrow => 'D’affilée';

  @override
  String streakMomentUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'jours',
      one: 'jour',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentWeek =>
      'Une semaine entière. Demain, une carte de plus sur les cinq est choisie pour toi.';

  @override
  String streakMomentNext(int next) {
    return 'Demain, ça fera $next.';
  }

  @override
  String get deeperWatchMore => 'Voir la vidéo';

  @override
  String get introTopicsTitle => 'Vingt sujets';

  @override
  String get introMixTitle => 'Tu choisis le mix';

  @override
  String get introMixLine =>
      'Baisse un sujet pour en voir moins, ou coupe-le pour de bon.';

  @override
  String get introThirtyTitle => 'Deux minutes par jour';

  @override
  String get introThirtyLine =>
      'Une notification, cinq cartes, et une série que tu ne voudras pas casser.';

  @override
  String introNotifyWhen(String time) {
    return 'Demain, $time';
  }

  @override
  String get introNotifyLine => 'Tes cinq sont prêtes.';

  @override
  String get introOneOfFive => '1 SUR 5';

  @override
  String get introDayOne => 'JOUR 2';

  @override
  String get introTapTomorrow => 'TOUCHE DEMAIN POUR SAVOIR';

  @override
  String get introDayOneTomorrow => 'JOUR 1 · AUJOURD’HUI';

  @override
  String get introDaySevenStreak => 'JOUR 7 · PREMIÈRE SÉRIE';

  @override
  String get introRainLine => 'Chaque matin, cinq nouvelles, tirées des vingt.';

  @override
  String get gameStepSixty1 => 'Huit affirmations, une minute';

  @override
  String get gameStepSixty2 => 'Touche Vrai ou Faux, vite';

  @override
  String get gameStepSixty3 => 'Garde ta série';

  @override
  String get gameStepBigger1 => 'Deux cartes, deux chiffres';

  @override
  String get gameStepBigger2 => 'Touche la plus grande';

  @override
  String get gameStepBigger3 => 'Découvre les vrais chiffres';

  @override
  String get gameStepRange1 => 'Devine le nombre';

  @override
  String get gameStepRange2 => 'Choisis la largeur de ta fourchette';

  @override
  String get gameStepRange3 => 'Étroite et juste rapporte le plus';

  @override
  String get gameStepOrder1 => 'Quatre moments de l\'histoire';

  @override
  String get gameStepOrder2 => 'Remets-les dans l\'ordre';

  @override
  String get gameStepOrder3 => 'Découvre les années';

  @override
  String get gameVerdictTop => 'Sans faute !';

  @override
  String get gameVerdictGood => 'Superbe !';

  @override
  String get gameVerdictOk => 'Bien joué';

  @override
  String get gameVerdictLow => 'Continue';

  @override
  String get gameNoBest => 'Ta première partie';

  @override
  String get personalWhyTitle => 'Pourquoi veux-tu apprendre ?';

  @override
  String get personalWhyLine => 'Choisis celle qui te ressemble le plus.';

  @override
  String get personalWhyWork => 'Pour le travail';

  @override
  String get personalWhyWorkLine => 'Plus affûté dans ce que je fais';

  @override
  String get personalWhyCuriosity => 'Par curiosité';

  @override
  String get personalWhyCuriosityLine =>
      'J\'aime savoir comment marchent les choses';

  @override
  String get personalWhyImpress => 'Pour impressionner';

  @override
  String get personalWhyImpressLine => 'De quoi briller au dîner';

  @override
  String get personalTimeTitle => 'Combien de temps par jour ?';

  @override
  String get personalTimeLine =>
      'Peu mais souvent vaut mieux que beaucoup, rarement.';

  @override
  String personalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get personalTime2Line => 'Le temps d\'un café';

  @override
  String get personalTime5Line => 'Cinq cartes, sans se presser';

  @override
  String get personalTime10Line => 'Cinq cartes et le pourquoi derrière';

  @override
  String get personalWhenTitle => 'Quand lis-tu d\'habitude ?';

  @override
  String get personalWhenLine =>
      'On te le rappellera à ce moment-là. Modifiable à tout moment.';

  @override
  String get personalWhenMorning => 'Le matin';

  @override
  String get personalWhenLunch => 'Pendant une pause';

  @override
  String get personalWhenEvening => 'Le soir';

  @override
  String get personalGoalTitle => 'Fixe-toi un objectif';

  @override
  String personalGoalLine(int minutes) {
    return '$minutes minutes par jour. Combien de jours d\'affilée ?';
  }

  @override
  String get personalGoalUnit => 'jours d\'affilée';

  @override
  String get personalGoalPopular => 'Recommandé';

  @override
  String personalGoalCommit(int days) {
    return 'Je fais $days jours';
  }

  @override
  String get personalGoalMeaning3 => 'Un premier goût';

  @override
  String get personalGoalMeaning3Line => 'Assez pour voir si c\'est pour toi.';

  @override
  String get personalGoalMeaning7 => 'Une semaine entière';

  @override
  String get personalGoalMeaning7Line => 'Sept jours, trente-cinq cartes.';

  @override
  String get personalGoalMeaning14 => 'Deux semaines entières';

  @override
  String get personalGoalMeaning14Line =>
      'Quatorze jours, soixante-dix cartes.';

  @override
  String get personalGoalMeaning30 => 'Un mois entier';

  @override
  String get personalGoalMeaning30Line =>
      'Trente jours, cent cinquante cartes.';

  @override
  String personalGoalCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count choses nouvelles que tu sauras',
      one: '1 chose nouvelle que tu sauras',
    );
    return '$_temp0';
  }

  @override
  String get paywallWhyWorkTitle => 'Au travail,\non ne te la fait pas.';

  @override
  String get paywallWhyWorkMark => 'la fait pas.';

  @override
  String get paywallWhyCuriousTitle => 'La curiosité, oui.\nLa crédulité, non.';

  @override
  String get paywallWhyCuriousMark => 'La curiosité, oui.';

  @override
  String get paywallWhyImpressTitle =>
      'La meilleure histoire.\nEt elle est vraie.';

  @override
  String get paywallWhyImpressMark => 'vraie.';

  @override
  String streakGoalKept(int goal) {
    return '$goal d\'affilée : objectif tenu.';
  }

  @override
  String streakGoalToGo(int goal, int left) {
    return 'Ton objectif : $goal d\'affilée. Encore $left.';
  }

  @override
  String get moreLikeThis => 'Plus comme ça';

  @override
  String moreOfSubject(String subject) {
    return 'Plus de $subject';
  }

  @override
  String lessOfSubject(String subject) {
    return 'Moins de $subject';
  }

  @override
  String get notifPreTitle => 'Tes cinq, à l’heure';

  @override
  String get notifPreLine =>
      'Une seule notification par jour, avec la question qui t’attend. Tu peux changer l’heure dans Profil.';

  @override
  String get notifPreYes => 'Activer';

  @override
  String get notifPreNotNow => 'Pas maintenant';

  @override
  String placePillNear(String place) {
    return 'Près de $place';
  }

  @override
  String placePillIn(String place) {
    return 'En $place';
  }

  @override
  String get newsAllOfToday => 'Tout aujourd\'hui';

  @override
  String get newsTodaysNews => 'L\'actu du jour';

  @override
  String get newsOverview => 'Vue d\'ensemble';

  @override
  String get newsExplainSimply => 'Expliqué simplement';

  @override
  String get newsTwoSides => 'Deux camps';

  @override
  String get newsHowWeGotHere => 'Comment on en est arrivé là';

  @override
  String get newsListen => 'Écouter';

  @override
  String get newsListenAll => 'Tout écouter';

  @override
  String newsMinutes(int n) {
    return '$n min';
  }

  @override
  String newsDeskToday(String desk) {
    return '$desk aujourd\'hui';
  }

  @override
  String newsStories(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String get newsSeeAll => 'Tout voir';

  @override
  String get newsLead => 'À la une';

  @override
  String get newsMoreLikeThis => 'Plus d\'articles comme celui-ci ?';

  @override
  String get newsSourcesChecked => 'Chaque fait vérifié auprès d\'elles';

  @override
  String get profileTipTitle => 'À ta façon';

  @override
  String get profileTipLine =>
      'Dans le Profil, tu peux changer tes sujets, choisir les compétences à développer et déplacer ton rappel.';

  @override
  String get profileTipOpen => 'Ouvrir le profil';

  @override
  String get profileTipLater => 'Plus tard';

  @override
  String get profileTipEyebrow => 'Dans le profil';

  @override
  String get notifPreNow => 'maintenant';

  @override
  String get profileTipShort =>
      'Tout ceci se change à tout moment dans le profil.';

  @override
  String get profileTipSubjects => 'Sujets';

  @override
  String get profileTipSkills => 'Compétences';

  @override
  String get profileTipReminder => 'Rappel';

  @override
  String get profileGuideTitle => 'C\'est ici que tu règles Astute';

  @override
  String get profileGuideLine =>
      'Sujets et compétences juste en dessous. Le rappel, derrière l’engrenage.';

  @override
  String get profileGuideClose => 'Fermer';

  @override
  String get learnTitle => 'Apprendre';

  @override
  String get learnLine =>
      'De dix minutes à une heure : choisis selon le temps que tu as.';

  @override
  String get learnMiniTitle => 'Cours';

  @override
  String get learnMiniLine =>
      'Un thème en dix cartes, du plus facile au plus difficile.';

  @override
  String get learnMiniDuration => '10 cartes · ~10 min';

  @override
  String learnLevel(int n) {
    return 'Niveau $n';
  }

  @override
  String get learnCoursesTitle => 'Cours';

  @override
  String get learnCoursesLine =>
      'De longues leçons à lire, écouter et regarder.';

  @override
  String learnCourseDuration(int n, int minutes) {
    return '$n leçons · $minutes min';
  }

  @override
  String get learnBooksTitle => 'Livres';

  @override
  String get learnBooksLine => 'Un livre entier en 15 minutes environ.';

  @override
  String get learnBookDuration => '~15 min · à lire ou à écouter';

  @override
  String get learnContinueCourse => 'Continuer avec le cours';

  @override
  String get learnSeeAll => 'Tout voir';

  @override
  String get learnMiniKicker => 'Cours';

  @override
  String get learnCourseKicker => 'Un cours sur ce thème';

  @override
  String coverMiniLabel(int n) {
    return 'Cours · $n cartes';
  }

  @override
  String get coverCourseLabel => 'Cours';

  @override
  String signingInWithMethod(String method) {
    return 'Connexion avec $method…';
  }

  @override
  String get signInVeilDone => 'C’est fait';

  @override
  String get signInVeilLine => 'Tes jours sont en lieu sûr';

  @override
  String get tfWhy => 'Pourquoi';

  @override
  String get tfRightShort => 'Exact.';

  @override
  String tfWrongShort(String side) {
    return 'C\'est $side.';
  }

  @override
  String get fiveIntroHead => 'Cinq questions. Cinq sujets. Un score.';

  @override
  String get fiveIntroLine =>
      'Les mêmes cinq pour tout le monde aujourd’hui. Réponds, valide, et vois où tu te situes.';

  @override
  String get fiveIntroMinutes => 'Environ 2 min';

  @override
  String fiveIntroPoints(int max) {
    return '$max points';
  }

  @override
  String fiveIntroPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n joueurs pour l’instant',
      one: '1 joueur pour l’instant',
    );
    return '$_temp0';
  }

  @override
  String fiveIntroStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours d’affilée',
      one: '1 jour d’affilée',
    );
    return '$_temp0';
  }

  @override
  String get fiveStart => 'Jouer';

  @override
  String fiveResume(int n, int total) {
    return 'Continuer · $n sur $total';
  }

  @override
  String fiveVerdict(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      '0': 'Cinq coriaces aujourd’hui.',
      '1': 'Une juste. Cinq autres demain.',
      '2': 'Deux justes. Pas mal du tout.',
      '3': 'Trois justes. Solide.',
      '4': 'Quatre justes. Affûté.',
      '5': 'Les cinq. Sans faute.',
      'other': '$right justes.',
    });
    return '$_temp0';
  }

  @override
  String get fiveReview => 'Revoir';

  @override
  String get fiveScore => 'Score';

  @override
  String paywallFreeFirst(int n) {
    return '$n premières';
  }

  @override
  String get xwTitle => 'Les mots croisés du jour';

  @override
  String get xwTile => 'Mots croisés';

  @override
  String get xwSkill => 'Mémoire';

  @override
  String get xwAsks => 'L’actualité du jour, dans une petite grille.';

  @override
  String get xwRules =>
      'De petits mots croisés faits chaque matin avec l’actualité du jour : chaque réponse est un mot d’une des histoires, chaque définition une phrase de l’histoire elle-même. Ils mesurent ce qui te reste de tes lectures.';

  @override
  String get xwHow =>
      'Les réponses font de quatre à huit lettres, sans espaces ni accents.';

  @override
  String get xwMadeFrom => 'Faits avec';

  @override
  String get xwEvergreen =>
      'Peu d’actualité aujourd’hui : la grille est faite de choses qui restent vraies.';

  @override
  String xwWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mots',
      one: '1 mot',
    );
    return '$_temp0';
  }

  @override
  String xwStoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count histoires',
      one: '1 histoire',
    );
    return '$_temp0';
  }

  @override
  String get xwAcross => 'Horizontalement';

  @override
  String get xwDown => 'Verticalement';

  @override
  String xwClueHead(int number, String direction) {
    return '$number $direction';
  }

  @override
  String get xwClues => 'Définitions';

  @override
  String get xwReveal => 'Révéler';

  @override
  String get xwRevealHint => 'Révéler une lettre, un mot ou la grille';

  @override
  String get xwDelete => 'Effacer';

  @override
  String get xwPrev => 'Définition précédente';

  @override
  String get xwNext => 'Définition suivante';

  @override
  String get xwCheck => 'Vérifier';

  @override
  String get xwCheckHint => 'Vérifier une lettre, un mot ou la grille';

  @override
  String get xwCheckLine =>
      'Les lettres fausses sont marquées. Les réponses restent cachées.';

  @override
  String get xwRevealLine => 'Chaque lettre révélée est comptée.';

  @override
  String get xwThisLetter => 'Cette lettre';

  @override
  String get xwThisWord => 'Ce mot';

  @override
  String get xwWholeGrid => 'Toute la grille';

  @override
  String xwOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Presque : $count lettres sont fausses.',
      one: 'Presque : 1 lettre est fausse.',
    );
    return '$_temp0';
  }

  @override
  String xwCheckOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lettres sont fausses.',
      one: '1 lettre est fausse.',
    );
    return '$_temp0';
  }

  @override
  String get xwCheckFine => 'Tout est juste pour l\'instant.';

  @override
  String get xwCheckEmpty => 'Rien à vérifier pour l\'instant.';

  @override
  String xwChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lettres fausses ont été signalées.',
      one: '1 lettre fausse a été signalée.',
    );
    return '$_temp0';
  }

  @override
  String get xwMarked => 'marquée fausse';

  @override
  String xwSolved(String time) {
    return 'Résolu en $time';
  }

  @override
  String get xwClean => 'Chaque case à toi.';

  @override
  String get xwFromNews => 'Chaque mot était dans l’actualité du jour.';

  @override
  String xwHelped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Résolu, avec $count lettres révélées.',
      one: 'Résolu, avec 1 lettre révélée.',
    );
    return '$_temp0';
  }

  @override
  String get xwTime => 'Temps';

  @override
  String get xwShown => 'Lettres révélées';

  @override
  String get xwWords => 'Mots';

  @override
  String get xwStories => 'Les histoires de la grille';

  @override
  String xwSquare(int row, int column, String letter) {
    return 'Ligne $row, colonne $column, $letter';
  }

  @override
  String get xwEmpty => 'vide';

  @override
  String get newsWeek => 'Cette semaine';

  @override
  String get newsWeekTitle => 'La semaine en actualités';

  @override
  String newsWeekInMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Ta semaine en $n minutes',
      one: 'Ta semaine en une minute',
    );
    return '$_temp0';
  }

  @override
  String newsWeekCount(int stories, int themes) {
    String _temp0 = intl.Intl.pluralLogic(
      stories,
      locale: localeName,
      other: '$stories articles',
      one: '1 article',
    );
    String _temp1 = intl.Intl.pluralLogic(
      themes,
      locale: localeName,
      other: '$themes thèmes',
      one: '1 thème',
    );
    return '$_temp0 en $_temp1';
  }

  @override
  String newsWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jours d\'actualité pour l\'instant',
      one: '1 jour d\'actualité pour l\'instant',
    );
    return '$_temp0';
  }

  @override
  String get newsWeekListen => 'Écouter le résumé';

  @override
  String get newsWeekIntro => 'Ta semaine dans l\'actualité.';

  @override
  String get newsWeekOutro =>
      'C\'était ta semaine. Chaque article est dans l\'app quand tu veux en savoir plus.';

  @override
  String get newsWeekEmptyTitle => 'Ta semaine s\'écrit encore';

  @override
  String get newsWeekEmptyBody =>
      'Chaque édition du matin l\'enrichit. Reviens dans un jour ou deux pour toute la semaine, racontée en quelques minutes.';

  @override
  String get newsWeekTop => 'Les faits marquants';

  @override
  String get newsWeekOpen => 'Lire le résumé';

  @override
  String storyCardKind(int n) {
    return 'Histoire · $n scènes';
  }

  @override
  String get storyCardPlay => 'Touche pour la voir';

  @override
  String get todayCoverFull => 'Plein écran';

  @override
  String get todayCoverStory => 'Histoire';

  @override
  String get todayCoverStart => 'Commencer';

  @override
  String get todayCoverPlay => 'Lire';

  @override
  String get todayCoverHint => 'S’ouvre en plein écran';

  @override
  String get todayFullContinue => 'Continuer';

  @override
  String get playerPlaying => 'EN LECTURE';

  @override
  String get playerPreparing => 'PRÉPARATION';

  @override
  String get playerPaused => 'EN PAUSE';

  @override
  String get playerContinueListening => 'REPRENDRE L\'ÉCOUTE';

  @override
  String get playerPlayingFromQueue => 'DEPUIS TA LISTE';

  @override
  String get playerPlayingFromCourse => 'DEPUIS LE COURS';

  @override
  String get playerSpeed => 'Vitesse';

  @override
  String get playerSleep => 'Veille';

  @override
  String get sharpenCheckEyebrow => 'Mets-le en pratique';

  @override
  String get sharpenCheckRight => 'Juste';

  @override
  String get sharpenCheckNotQuite => 'Pas tout à fait';

  @override
  String get sharpenExerciseEyebrow => 'Cette semaine';

  @override
  String get sharpenExerciseTake => 'Je le fais';

  @override
  String get sharpenExerciseTaken => 'Sur ta liste cette semaine';

  @override
  String get sharpenExerciseDone => 'Marquer comme fait';

  @override
  String get sharpenExerciseDoneSaid => 'Fait. Bien tenu.';

  @override
  String get sharpenTakeawayTitle => 'Ce que tu retiens';

  @override
  String get sharpenTakeawayLine =>
      'Choisis une phrase ou écris la tienne. Elle reste dans ton profil.';

  @override
  String get sharpenTakeawayHint => 'Avec tes mots';

  @override
  String get sharpenTakeawayKeep => 'Garder';

  @override
  String get sharpenTakeawayKept => 'Gardé dans ton profil';

  @override
  String sharpenReviewEyebrow(String title) {
    return 'Retour de $title';
  }

  @override
  String get sharpenTakeawaysProfile => 'Ce que tu as retenu';

  @override
  String paywallTrustLine(String date) {
    return 'Annule avant le $date et tu ne paies rien';
  }

  @override
  String get paywallRemindNote =>
      'On te prévient 2 jours avant la fin de ton essai';

  @override
  String get paywallGetTitle => 'Ce que tu obtiens';

  @override
  String get paywallFaqTitle => 'Questions';

  @override
  String get paywallFaqIncludeQ => 'Que comprend Astute+ ?';

  @override
  String get paywallFaqIncludeA =>
      'Les cinq cartes choisies pour toi. Un assistant IA qui te les explique en français. Tous les cours. Les livres en 15 minutes chacun, à lire ou à écouter. Une note par semaine sur tes erreurs. Les cartes sont en anglais pour l’instant.';

  @override
  String get paywallFaqRefundQ => 'Puis-je être remboursé ?';

  @override
  String get paywallFaqRefundA =>
      'Sur iPhone, c’est Apple qui décide : demande-lui. Sur Android, demande à Google, ou écris-nous.';

  @override
  String get paywallFaqForgetQ => 'Et si j’oublie d’annuler ?';

  @override
  String get paywallFaqForgetA =>
      'Si ton téléphone autorise les notifications d’Astute, on te prévient deux jours avant la fin d’un essai gratuit. Si tu es quand même débité, tu peux demander un remboursement à Apple ou à Google.';

  @override
  String get paywallFaqCancelQ => 'Comment annuler ?';

  @override
  String get paywallFaqCancelA =>
      'Quand tu veux, dans les abonnements de ton store : sur iPhone dans Réglages, sous ton nom, puis Abonnements ; sur Android dans le Play Store, sous Paiements et abonnements. Ou dans l’app : Profil → Réglages → Gérer l\'abonnement.';

  @override
  String get paywallFaqBeginnerQ => 'Est-ce pour les débutants ?';

  @override
  String get paywallFaqBeginnerA =>
      'Oui. Les cartes partent de ton niveau et suivent tes réponses, et chaque carte s’explique d’elle-même. Aucune base n’est nécessaire.';

  @override
  String get paywallFaqMissQ => 'Et si je rate un jour ?';

  @override
  String get paywallFaqMissA =>
      'Rien n’est perdu. Les jours lus restent là pour être rouverts et les cartes de demain t’attendent. Il n’y a rien à rattraper.';

  @override
  String get paywallReviewsTitle => 'Ce qu’en disent les lecteurs';

  @override
  String get paywallReviewSource => 'Google Play';

  @override
  String paywallReviewTranslated(String language) {
    return 'Traduit de : $language';
  }

  @override
  String get paywallLangItalian => 'italien';

  @override
  String get paywallTlToday => 'Aujourd’hui';

  @override
  String get paywallTlTodayLine =>
      'Accès complet : chaque carte, cours et livre';

  @override
  String get paywallTlRemindLine => 'On te prévient';

  @override
  String get paywallTlAlmostLine => 'Ton essai touche à sa fin';

  @override
  String get paywallTlStartLine =>
      'Ton abonnement commence, sauf si tu as annulé au moins 24 heures avant';

  @override
  String paywallHeroTitle(String month) {
    return 'Plus vif d’ici $month';
  }

  @override
  String paywallHeroPlan(String subjects) {
    return 'Ton programme : $subjects · 5 cartes par jour';
  }

  @override
  String get paywallHeroPlanPlain =>
      'Ton programme : 5 cartes par jour, à ton niveau';

  @override
  String paywallFinishBy(String date) {
    return 'Termine ton chemin d’ici le $date';
  }

  @override
  String get paywallBilledMonthly => 'facturé chaque mois';

  @override
  String paywallCancelBefore(String date) {
    return 'Annule 24 h avant le $date, tu ne paies rien';
  }

  @override
  String paywallTryFor(String price) {
    return 'Essayer pour $price';
  }

  @override
  String get paywallContinue => 'Continuer';

  @override
  String get paywallTrialHowTitle => 'Comment marche ton essai gratuit';

  @override
  String get paywallCompareTitle => 'Gratuit ou Astute+';

  @override
  String get paywallCompareFree => 'Gratuit';

  @override
  String get paywallCompareDaily => 'Cinq cartes par jour';

  @override
  String get paywallCompareWeekly => 'Les livres de la semaine';

  @override
  String get libraryTitle => 'Bibliothèque';

  @override
  String libraryBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n livres',
      one: '1 livre',
    );
    return '$_temp0';
  }

  @override
  String get libraryMyList => 'Enregistrés';

  @override
  String get libraryStarted => 'Commencés';

  @override
  String get libraryFinished => 'Terminés';

  @override
  String get libraryEmptyMyList =>
      'Enregistre un livre depuis sa page pour le lire plus tard.';

  @override
  String get libraryEmptyStarted =>
      'Les livres que tu commences apparaissent ici.';

  @override
  String get libraryEmptyFinished =>
      'Les livres lus jusqu\'au bout apparaissent ici.';

  @override
  String get libraryBrowseBooks => 'Parcourir les livres';

  @override
  String libraryProfileValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n livres dans ta liste',
      one: '1 livre dans ta liste',
      zero: 'Tes livres et tes cartes',
    );
    return '$_temp0';
  }

  @override
  String get bookAddToList => 'Ajouter à ma liste';

  @override
  String get bookRemoveFromList => 'Retirer de ma liste';

  @override
  String get bookAddedToList => 'Ajouté à ta liste';

  @override
  String get bookRemovedFromList => 'Retiré de ta liste';

  @override
  String sjKicker(String subject) {
    return 'Ton voyage en $subject';
  }

  @override
  String sjIdeasIn(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'idées apprises en $subject',
      one: 'idée apprise en $subject',
    );
    return '$_temp0';
  }

  @override
  String get sjRight => 'Justes';

  @override
  String get sjThisWeek => 'Cette semaine';

  @override
  String get sjToReview => 'À revoir';

  @override
  String get sjWeeks => 'Tes huit dernières semaines';

  @override
  String get sjWeeksLine => 'Idées apprises chaque semaine';

  @override
  String sjWeeksEmpty(String subject) {
    return 'Lis quelques cartes de $subject et tes semaines se rempliront ici.';
  }

  @override
  String sjLessons(int done, int total) {
    return '$done leçons sur $total';
  }

  @override
  String get sjContinue => 'Continuer';

  @override
  String get sjFinished => 'Terminé';

  @override
  String sjReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n idées à revoir',
      one: 'Une idée à revoir',
    );
    return '$_temp0';
  }

  @override
  String get sjReviewLine => 'Réponds-y encore avant qu\'elles s\'effacent.';

  @override
  String sjLockedTitle(String subject) {
    return 'Vois tout ton voyage en $subject';
  }

  @override
  String sjLockedLine(String subject) {
    return 'Chaque étape du chemin, ta précision, tes semaines et ce qu\'il faut revoir avant d\'oublier. Tout en $subject.';
  }

  @override
  String get sjUnlock => 'Débloquer avec Astute+';

  @override
  String coursesIndexLine(int subjects, int courses) {
    return '$subjects sujets · $courses cours';
  }

  @override
  String coursesSubjectLine(int courses, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      courses,
      locale: localeName,
      other: '$courses cours',
      one: 'Un cours',
    );
    return '$_temp0 · $lessons leçons';
  }

  @override
  String get voiceLimitEyebrow => 'Écoute';

  @override
  String get voiceLimitFreeTitle =>
      'C\'est tout pour l\'écoute gratuite aujourd\'hui';

  @override
  String get voiceLimitFreeBody =>
      'L\'offre gratuite lit quelques actus et leçons par jour. Avec Astute+, tu continues à écouter.';

  @override
  String get voiceLimitFreeAction => 'Continuer à écouter avec Astute+';

  @override
  String get voiceLimitNotNow => 'Pas maintenant';

  @override
  String get voiceLimitPlusTitle => 'Tu as beaucoup écouté aujourd\'hui';

  @override
  String voiceLimitPlusBody(String when) {
    return 'L\'écoute revient $when. En attendant, tout est là à lire.';
  }

  @override
  String voiceLimitAtTime(String time) {
    return 'à $time';
  }

  @override
  String voiceLimitTomorrowAt(String time) {
    return 'demain à $time';
  }

  @override
  String get voiceLimitOk => 'Compris';

  @override
  String get voiceUnavailableTitle =>
      'L\'écoute n\'est pas disponible pour le moment';

  @override
  String get voiceUnavailableBody =>
      'Réessaie dans un petit moment. Chaque actu et leçon reste à lire ici.';

  @override
  String get voiceOfflineTitle => 'Impossible de joindre Astute';

  @override
  String get voiceOfflineBody =>
      'Vérifie ta connexion, puis appuie de nouveau sur lecture.';

  @override
  String get voiceTomorrowTitle => 'L\'écoute revient demain';

  @override
  String get voiceTomorrowBody =>
      'Cette connexion a déjà beaucoup écouté aujourd\'hui. Chaque actu et leçon reste à lire ici.';

  @override
  String get coursesEmptyTitle => 'Les cours arrivent bientôt';

  @override
  String get coursesEmptyLine =>
      'Des cours longs à lire et à écouter sont en cours d’écriture. Les cours et les livres sont déjà là.';

  @override
  String get lessonSources => 'Sources';

  @override
  String get lessonKindRead => 'Lire';

  @override
  String get lessonKindListen => 'Écouter';

  @override
  String get lessonKindWatch => 'Regarder';

  @override
  String coursesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cours',
      one: '1 cours',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n leçons',
      one: '1 leçon',
    );
    return '$_temp0';
  }

  @override
  String partsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n parties',
      one: '1 partie',
    );
    return '$_temp0';
  }

  @override
  String lessonsDoneOf(int done, int total) {
    return '$done leçons sur $total terminées';
  }

  @override
  String doneOf(int done, int total) {
    return '$done sur $total terminées';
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
  String get courseStart => 'Commencer le cours';

  @override
  String get courseStartAgain => 'Recommencer';

  @override
  String courseContinueLesson(int n) {
    return 'Continuer · Leçon $n';
  }

  @override
  String get courseListenRest => 'Écouter la suite';

  @override
  String get courseListenAll => 'Écouter le cours';

  @override
  String coursePart(int n) {
    return 'Partie $n';
  }

  @override
  String lessonNumberA11y(String title, int n) {
    return '$title, leçon $n';
  }

  @override
  String get lessonDoneA11y => 'terminée';

  @override
  String get lessonLockedA11y => 'verrouillée';

  @override
  String get lessonLockedFirst => 'Termine d’abord la leçon précédente.';

  @override
  String lessonOfTotal(int n, int total) {
    return 'Leçon $n sur $total';
  }

  @override
  String get lessonFinishCourse => 'Terminer le cours';

  @override
  String get lessonDoneNext => 'C’est fait, suivante';

  @override
  String get lessonListen => 'Écouter cette leçon';

  @override
  String get audioForward15 => 'Avancer de 15 secondes';

  @override
  String get renewCancelIos =>
      'Se renouvelle seul. Résilie quand tu veux dans Réglages.';

  @override
  String get renewCancelAndroid =>
      'Se renouvelle seul. Résilie quand tu veux dans Google Play.';

  @override
  String learnForShelf(String skill) {
    return 'À apprendre : $skill';
  }

  @override
  String get learnForLine => 'Des cartes pour ce que tu veux apprendre.';

  @override
  String get libraryForYou => 'Pour toi';

  @override
  String get threePicked =>
      'Choisies pour toi aujourd’hui. Une minute environ.';

  @override
  String get slotTitle => 'Le choix du jour';

  @override
  String get slotSame => 'La même chose pour tout le monde aujourd’hui.';

  @override
  String get slotPicked => 'Choisies pour toi aujourd’hui.';

  @override
  String get slotOpen => 'Ouvrir';

  @override
  String get slotWatch => 'Regarder';

  @override
  String slotHead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n questions. Un score.',
      one: 'Une question. Un score.',
    );
    return '$_temp0';
  }

  @override
  String get messageHide => 'Masquer ce message';

  @override
  String get messageOpen => 'Ouvrir';

  @override
  String get messageNotNow => 'Pas maintenant';

  @override
  String get playerBack15 => 'Reculer de 15 secondes';

  @override
  String get playerForward15 => 'Avancer de 15 secondes';

  @override
  String get archiveSearchEvery => 'Chercher dans toutes les cartes';

  @override
  String get crowdTitle => 'Comment les lecteurs ont répondu';

  @override
  String get crowdTodayTitle => 'Comment les joueurs du jour ont répondu';

  @override
  String get crowdSidesTitle => 'Ce que disent les autres';

  @override
  String crowdRight(int pct) {
    return '$pct % ont trouvé';
  }

  @override
  String crowdAnswers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count réponses',
      one: '1 réponse',
    );
    return '$_temp0';
  }

  @override
  String crowdPlayers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count joueurs aujourd\'hui',
      one: '1 joueur aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String crowdFewSoFar(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count lecteurs ont répondu pour l\'instant.',
      one: '1 lecteur a répondu pour l\'instant.',
    );
    return '$_temp0';
  }

  @override
  String crowdPct(int pct) {
    return '$pct %';
  }

  @override
  String get crowdYou => 'Toi';

  @override
  String get crowdRightAnswer => 'Bonne réponse';

  @override
  String get crowdAnswerMark => 'Réponse';

  @override
  String crowdMedian(String value) {
    return 'Réponse médiane : $value';
  }

  @override
  String crowdAverage(String value) {
    return 'Réponse moyenne : $value';
  }

  @override
  String crowdSameSide(int pct) {
    return '$pct % sont de ton côté';
  }

  @override
  String get crowdTooLow => 'Trop bas';

  @override
  String get crowdTooHigh => 'Trop haut';

  @override
  String subjLevelNode(int n) {
    return 'Niveau $n';
  }

  @override
  String subjLevelToNext(int n, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n points',
      one: '$n point',
    );
    return '$_temp0 avant le niveau $next';
  }

  @override
  String subjLevelRead(String subject) {
    return 'Lire $subject';
  }

  @override
  String get subjLevelDone => 'Fait';

  @override
  String subjLevelUpLine(String subject, int n) {
    return '$subject, niveau $n';
  }

  @override
  String subjLevelUpTitle(String tier) {
    return 'Ton nouveau rang : $tier.';
  }

  @override
  String get subjLevelUpGo => 'Continuer';

  @override
  String get subjTier1 => 'Curieux';

  @override
  String get subjTier2 => 'Passionné';

  @override
  String get subjTier3 => 'Expert';

  @override
  String get subjTier4 => 'Érudit';

  @override
  String get subjTier5 => 'Maître';

  @override
  String cardLevelChip(int n) {
    return 'NIV. $n';
  }

  @override
  String dayEndKicker(String day, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes',
      one: '$n carte',
    );
    return '$day · $_temp0';
  }

  @override
  String dayEndAll(String w, int n) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'three': 'Tu as lu les trois.',
      'four': 'Tu as lu les quatre.',
      'five': 'Tu as lu les cinq.',
      'six': 'Tu as lu les six.',
      'other': 'Tu as lu les $n.',
    });
    return '$_temp0';
  }

  @override
  String dayEndSome(int read, int n) {
    return '$read cartes lues sur $n.';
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
      other: 'Encore $n points en $subject',
      one: 'Encore un point en $subject',
    );
    return '$_temp0';
  }

  @override
  String dayEndNextTier(String tier) {
    return 'et tu deviens $tier.';
  }

  @override
  String dayEndNextLevel(int n) {
    return 'et tu passes au niveau $n.';
  }

  @override
  String get dayEndGo => 'À demain';

  @override
  String get improvingKickerFirst => 'Ta première semaine';

  @override
  String get improvingKicker => 'Ces derniers jours';

  @override
  String improvingTitle(String subject) {
    return 'Tu réponds mieux en $subject.';
  }

  @override
  String get improvingTitleAll => 'Tu réponds mieux.';

  @override
  String get improvingOutOf => 'sur 10';

  @override
  String improvingDelta(int n, String day) {
    return '+$n depuis $day';
  }

  @override
  String get improvingCaption => 'bonnes réponses, ces derniers jours';

  @override
  String get improvingToday => 'Aujourd’hui';

  @override
  String get improvingAlso => 'Ici aussi';

  @override
  String improvingRowOutOf(int n) {
    return '$n sur 10';
  }

  @override
  String get improvingGo => 'Continuer';

  @override
  String get weekGoalKicker => 'Cette semaine';

  @override
  String weekGoalTitle(String w) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'zero': 'Aucun jour pour l’instant.',
      'one': 'Un jour sur sept.',
      'two': 'Deux jours sur sept.',
      'three': 'Trois jours sur sept.',
      'four': 'Quatre jours sur sept.',
      'five': 'Cinq jours sur sept.',
      'six': 'Six jours sur sept.',
      'other': 'Sept jours sur sept.',
    });
    return '$_temp0';
  }

  @override
  String weekGoalNeed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Encore $n jours et la semaine est complète.',
      one: 'Encore un jour et la semaine est complète.',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalFull => 'Objectif de la semaine atteint.';

  @override
  String get weekGoalMissed =>
      'Celle-ci ne sera plus complète. On repart lundi.';

  @override
  String get weekGoalToday => 'auj.';

  @override
  String weekGoalRun(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n semaines complètes d’affilée',
      one: 'Une semaine complète',
      zero: 'Pas encore de semaine complète',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalRunNext => 'Celle-ci peut être la prochaine.';

  @override
  String weekGoalJollies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jokers. ',
      one: '1 joker. ',
      zero: 'Pas encore de joker. ',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalJollyHow =>
      'Chacun couvre un jour manqué. Tu en gagnes un à chaque semaine complète.';

  @override
  String get weekGoalGo => 'Continuer';

  @override
  String weekGoalNudgeTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Dès demain, $n jours pour une semaine complète',
      one: 'Plus qu’un jour pour une semaine complète',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalNudgeBody => 'Demain, cinq cartes suffisent.';

  @override
  String get journeyChapterWeekGoal => 'L’objectif de la semaine';

  @override
  String get journeyChapterLevels => 'Niveaux';

  @override
  String get lessHintTitle => 'Pas pour toi ?';

  @override
  String lessHintBody(String subject) {
    return 'Fais-la glisser vers le bas. Dès demain, moins de cartes $subject.';
  }

  @override
  String get lessHintOk => 'Compris';

  @override
  String lessToast(String subject) {
    return 'Moins de cartes $subject';
  }

  @override
  String get lessToastWhen => 'Dès demain';

  @override
  String understoodLess(String subject) {
    return 'Moins de $subject.';
  }

  @override
  String understoodMonth(int after, int before) {
    return 'Dès demain, environ $after par mois au lieu de $before. Tes autres sujets prennent la place.';
  }

  @override
  String get understoodOk => 'D’accord';

  @override
  String get understoodChange => 'Changer le mélange';

  @override
  String get suggestEyebrow => 'Cette semaine';

  @override
  String suggestLine(int n, String genre) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tu as lu jusqu’au bout $n cartes sur $genre.',
      one: 'Tu as lu jusqu’au bout une carte sur $genre.',
    );
    return '$_temp0';
  }

  @override
  String suggestMore(String genre) {
    return 'Plus de $genre';
  }

  @override
  String get suggestNo => 'Non merci';

  @override
  String suggestDone(String genre) {
    return 'Plus de $genre dès demain';
  }

  @override
  String get skillsHubTitle => 'Compétences';

  @override
  String get skillsHubLine => 'Pas ce que tu sais : ce que tu sais faire.';

  @override
  String get skillsHubTop => 'La plus entraînée';

  @override
  String skillsHubWeek(String n) {
    return '$n cette semaine';
  }

  @override
  String get skillsHubPick => 'Choisis quoi entraîner';

  @override
  String get skillMoves => 'Ce qu\'elle entraîne';

  @override
  String skillMoveRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartes lues',
      one: '1 carte lue',
      zero: 'À découvrir',
    );
    return '$_temp0';
  }

  @override
  String get skillCards => 'Cartes';

  @override
  String get skillBooks => 'Des livres pour l\'entraîner';

  @override
  String get skillBooksStart => 'Commence ici';

  @override
  String get skillTodayDone => 'L\'entraînement du jour est terminé.';

  @override
  String get skillTodayMore => 'Continuer à s\'entraîner';

  @override
  String get skillMoveNew => 'Pas encore essayé';

  @override
  String get skillTrain => 'S\'entraîner 5 minutes';

  @override
  String get areaCanDo => 'Ce que tu sauras faire';

  @override
  String get areaContinue => 'Continuer le chemin';

  @override
  String get areaStart => 'Commencer le chemin';

  @override
  String get areaStepDone => 'Fait';

  @override
  String get firstPairsTitle => 'Laquelle ouvrirais-tu ?';

  @override
  String get firstPairsBody =>
      'Touche celle qui t’attire. Quatre choix rapides.';

  @override
  String get firstPairsNeither => 'Aucune des deux';

  @override
  String get firstMirrorTitle => 'Voici ce que nous avons compris de toi';

  @override
  String firstMirrorLoves(String subjects) {
    return 'Ce qui t’attire : $subjects.';
  }

  @override
  String get firstMirrorOpen =>
      'Tout t’intéresse, alors nous commençons large.';

  @override
  String get firstMirrorToday =>
      'Tes cinq cartes du jour partent de là. Chaque jour de lecture, elles te ressemblent davantage.';

  @override
  String get firstMirrorWhen => 'À quel moment demain ?';

  @override
  String get firstMirrorFix => 'Ce n\'est pas moi. Corriger';

  @override
  String get skillsPickLine => 'Choisis ce que tu veux améliorer.';

  @override
  String get sixthMore => 'Ça ne s’arrête pas à cinq.';

  @override
  String get sixthMoreLine =>
      'De nouvelles cartes et des livres t’attendent dans Explorer.';

  @override
  String get goalsTitle => 'Cours';

  @override
  String get goalsLine => 'Un objectif chacun, pas à pas.';

  @override
  String goalStep(int n) {
    return 'Étape $n';
  }

  @override
  String get goalFirst => 'Où en es-tu ?';

  @override
  String get goalFirstLine => 'Trois questions avant de commencer';

  @override
  String get goalProve => 'Prouve-le';

  @override
  String get goalProveLine => 'Nouvelles questions, sans aide';

  @override
  String get goalStart => 'Commencer';

  @override
  String get goalGoOn => 'Continuer';

  @override
  String get goalUnlock => 'Débloquer tous les cours';

  @override
  String get goalFreeLine =>
      'Le premier cours que tu commences est gratuit, en entier.';

  @override
  String goalScore(int n, int m) {
    return '$n sur $m';
  }

  @override
  String get goalBefore => 'Avant';

  @override
  String get goalNow => 'Maintenant';

  @override
  String get goalNotYet => 'Pas encore.';

  @override
  String get goalNotYetLine =>
      'Revois les étapes, puis essaie de nouvelles questions.';

  @override
  String get goalAgain => 'Revoir';

  @override
  String get goalNext => 'Choisis le prochain cours';

  @override
  String get goalReached => 'Objectif atteint';

  @override
  String get goalSaid => 'Ta première réponse';

  @override
  String get goalTry => 'Essaie';

  @override
  String get goalLater => 'Une semaine plus tard';

  @override
  String get goalLaterLine => 'Pour voir si c’est resté';

  @override
  String get goalKept => 'C’est resté.';

  @override
  String get hardTitle => 'La plupart se trompent';

  @override
  String get hardLine => 'Et toi ?';

  @override
  String get hardRight => 'ont trouvé';

  @override
  String get journeySaySure => 'Ton assurance annoncée';

  @override
  String get journeyAreRight => 'Tes bonnes réponses';

  @override
  String get newsAsk => 'Pose une question sur cette info';

  @override
  String get newsAskMatters => 'Pourquoi c’est important ?';

  @override
  String get newsAskNext => 'Et maintenant ?';

  @override
  String get newsAskMe => 'Qu’est-ce que ça change pour moi ?';

  @override
  String get newsAskMore => 'Pose une autre question…';

  @override
  String get newsAskNote => 'Écrit par l’IA. Elle peut se tromper.';

  @override
  String lessonUpNext(int n, int total) {
    return 'Ensuite · Leçon $n sur $total';
  }

  @override
  String firstDayOfGoal(String n, String goal) {
    return '$n sur $goal';
  }

  @override
  String get aiWordsTitle => 'On l’envoie à Claude ?';

  @override
  String get aiWordsBody =>
      'Ce que tu écris va à Claude, l’IA d’Anthropic, sans ton nom. Pour la note de la semaine, tes chiffres y vont aussi. Change d’avis quand tu veux : Profil → Réglages.';

  @override
  String get aiWordsYes => 'Oui, envoyer';

  @override
  String get aiWordsRow => 'Questions à l’IA';

  @override
  String get aiWordsRowLine =>
      'Ce que tu écris à l’assistant, et tes chiffres pour la note de la semaine, vont à Claude, l’IA d’Anthropic. Jamais ton nom.';

  @override
  String get perkListenTitle => 'Écoute au lieu de lire';

  @override
  String get perkListenLine =>
      'Les cinq du jour et les livres, lus en anglais, même écran verrouillé.';

  @override
  String paywallFiveDiff(int n) {
    return 'Gratuitement, $n sur 5 sont choisies pour toi. Avec Astute+, les 5.';
  }

  @override
  String get paywallListenTitle => 'Écoute les cinq,\nchaque jour.';

  @override
  String get paywallListenMark => 'les cinq,';

  @override
  String get paywallListenLine =>
      'Gratuitement, la première du jour. Avec Astute+, les cinq, et les livres.';

  @override
  String get paywallAskTitle => 'Fais-toi expliquer\nchaque carte.';

  @override
  String get paywallAskMark => 'chaque carte.';

  @override
  String get paywallAskLine =>
      'Une IA répond : en mots simples, des deux côtés, ou à ta question.';

  @override
  String get paywallBooksTitle => 'Chaque livre,\nen 15 minutes.';

  @override
  String get paywallBooksMark => '15 minutes.';

  @override
  String get paywallBooksLine =>
      'Gratuitement, les livres de la semaine. Avec Astute+, tous, à lire ou à écouter.';

  @override
  String get restoreShort => 'Restaurer';

  @override
  String get termsShort => 'Conditions';

  @override
  String get privacyShort => 'Confidentialité';

  @override
  String get playerOptions => 'Plus d’options';

  @override
  String get playerAtEnd => 'À la fin';

  @override
  String get playerAtTheEnd => 'À la fin';

  @override
  String get playerQueue => 'À suivre';

  @override
  String get playerUpNext => 'À suivre';

  @override
  String get playerNothingNext => 'Rien d’autre ensuite';

  @override
  String playerItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n titres',
      one: '$n titre',
    );
    return '$_temp0';
  }

  @override
  String get playerAutoplay => 'Lecture auto';

  @override
  String get playerPlayNow => 'Écouter maintenant';

  @override
  String get playerPlayNext => 'Écouter ensuite';

  @override
  String get playerRemove => 'Retirer de la liste';

  @override
  String get playerRestart => 'Écouter depuis le début';

  @override
  String get playerQueueEmpty => 'Ajoute des leçons avec « Écouter ensuite ».';

  @override
  String get playerCourseEnds => 'Le cours s’arrête ici.';

  @override
  String get playerStarted => 'commencée';

  @override
  String get playerSleepTimer => 'Minuteur';

  @override
  String playerStopsIn(String time) {
    return 'Arrêt dans $time';
  }

  @override
  String get playerSleepLine => 'La voix baisse. Tu reprends au même endroit.';

  @override
  String get playerSleepOff => 'Désactivé';

  @override
  String get playerSleepTurnOff => 'Désactiver';

  @override
  String get playerMinUnit => 'min';

  @override
  String get playerHourUnit => 'heure';

  @override
  String playerMinutesSaid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutes',
      one: '$n minute',
    );
    return '$_temp0';
  }

  @override
  String get playerHourSaid => '1 heure';

  @override
  String get playerEndLesson => 'Fin de cette leçon';

  @override
  String get playerEndPart => 'Fin de cette partie';

  @override
  String get playerEndPartShort => 'À la fin';

  @override
  String playerLessonIn(int n, String course) {
    return 'Leçon $n · $course';
  }

  @override
  String get courseInProgress => 'EN COURS';

  @override
  String get cardHint => 'INDICE';

  @override
  String get recordShareTitle => 'Partage ton historique';

  @override
  String get recordSharePrivate => 'Toi seul vois tes réponses';

  @override
  String get recordCardHead => 'MON HISTORIQUE';

  @override
  String recordSaid(String pct) {
    return 'J’étais sûr à $pct';
  }

  @override
  String recordRight(String pct) {
    return 'J’avais raison $pct du temps.';
  }

  @override
  String recordEven(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Calibré, à $n points près',
      one: 'Calibré, à $n point près',
    );
    return '$_temp0';
  }

  @override
  String recordOver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Trop sûr de $n points',
      one: 'Trop sûr de $n point',
    );
    return '$_temp0';
  }

  @override
  String recordUnder(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Trop peu sûr de $n points',
      one: 'Trop peu sûr de $n point',
    );
    return '$_temp0';
  }

  @override
  String recordCalls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n réponses',
      one: '$n réponse',
    );
    return '$_temp0';
  }

  @override
  String recordMissing(String what) {
    return 'M’échappe encore : $what';
  }

  @override
  String recordShareWords(String calls, int said, int right, String verdict) {
    return 'Mon jugement, mesuré sur $calls :\n\nJ’étais sûr à $said %.\nJ’avais raison $right % du temps.\n$verdict.\n\nEt le tien, il serait à combien ?';
  }

  @override
  String get notifyDailyName => 'Cartes du jour';

  @override
  String get notifyDailyLine => 'Le rappel que tes cinq sont prêtes.';

  @override
  String get notifyVoiceName => 'Leçons à voix haute';

  @override
  String get notifyVoiceLine => 'Ce que tu écoutes, avec les commandes.';

  @override
  String get firstDaysTitle => 'Tes premiers jours';

  @override
  String get firstDaysBest => 'La meilleure carte jusqu’ici';

  @override
  String get firstOfferPlusLineAi =>
      'Les cinq cartes choisies pour toi, tous les cours, des livres en 15 minutes et un assistant pour chaque carte.';

  @override
  String get skillsAskLine =>
      'Dans Explorer, tu trouveras des cartes et des livres pour ça. Tu peux changer à tout moment dans le profil.';

  @override
  String get sixthCourseFree => 'Ton premier cours est gratuit.';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String pathChapterOf(int n, int total) {
    return 'Chapitre $n sur $total';
  }

  @override
  String pathStepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n étapes',
      one: '1 étape',
    );
    return '$_temp0';
  }

  @override
  String pathMoreSteps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n étapes de plus',
      one: '1 étape de plus',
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
  String get pathCheck => 'Teste-toi';

  @override
  String get pathWalked => 'Tu as terminé ce chemin.';

  @override
  String get pathFreeNote => 'La première étape de chaque chemin est gratuite.';

  @override
  String get pathOpenAll => 'Ouvrir tous les chemins';

  @override
  String get pathStepDone => 'Étape terminée.';

  @override
  String get pathChapterDone => 'Chapitre terminé.';

  @override
  String get pathBack => 'Retour au chemin';

  @override
  String pathStepMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Encore $n cartes dans cette étape',
      one: 'Encore une carte dans cette étape',
    );
    return '$_temp0';
  }

  @override
  String get pathStepMoreLine =>
      'Avec Astute+, chaque chemin est à toi, de la première étape à la dernière.';

  @override
  String get pathCheckAll => 'Tu as tout retenu.';

  @override
  String get pathCheckMost => 'Tu as retenu l’essentiel.';

  @override
  String get pathCheckSome =>
      'Une partie t’a échappé. Relis le chapitre, puis essaie d’autres questions.';

  @override
  String get pathCheckAgain => 'Essayer d’autres questions';

  @override
  String get yourPaths => 'Tes chemins';

  @override
  String get everyPath => 'Tous les chemins';

  @override
  String get booksAndCourses => 'Livres et cours';

  @override
  String get craftingFive => 'Je choisis tes cinq premières…';

  @override
  String get giftEndRight => 'réponses justes';

  @override
  String giftEndSubjects(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'sujets',
      one: 'sujet',
    );
    return '$_temp0';
  }

  @override
  String get giftLossBooks =>
      'Les livres gratuits de la semaine et ton premier cours. Les autres restent avec Astute+.';

  @override
  String get topTenTitle => 'Le top 10 d’Astute';

  @override
  String get topTenLine => 'Les dix à montrer en premier à un ami.';

  @override
  String get topTenLineMonday =>
      'Les dix à montrer à un ami. Nouvelles chaque lundi.';

  @override
  String get topTenAllRead => 'Les dix sont lues.';

  @override
  String get topTenAllReadMonday => 'Les dix sont lues. Dix nouvelles lundi.';

  @override
  String dailyTomorrow(String what) {
    return 'Demain : $what';
  }

  @override
  String pathFirst(String step) {
    return 'D’abord, $step.';
  }

  @override
  String get pathFirstLine =>
      'Avec le forfait gratuit, chaque étape s’ouvre quand tu as fini la précédente. Avec Astute+, tu peux sauter des étapes.';

  @override
  String get pathSkipAhead => 'Sauter des étapes avec Astute+';

  @override
  String get booksOfTheWeek => 'Les livres de la semaine';

  @override
  String get booksNewMonday => 'De nouveaux chaque lundi';

  @override
  String threeGotWrong(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said sur $of se sont trompés',
      zero: 'Tous les autres ont bon aussi',
    );
    return '$_temp0';
  }

  @override
  String threeGotWrongToo(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said sur $of se sont trompés aussi',
      zero: 'Tous les autres ont bon',
    );
    return '$_temp0';
  }

  @override
  String threeCloserThan(int beaten, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      beaten,
      locale: localeName,
      other: 'Plus proche que $said sur $of',
      zero: 'Tous les autres étaient plus proches',
    );
    return '$_temp0';
  }

  @override
  String get threeAmongFirst =>
      'Tu es parmi les premiers à répondre aujourd’hui';

  @override
  String get widgetStreakTitle => 'Jours de série';

  @override
  String get nudgeAnswerTitle => 'La réponse est là';

  @override
  String get trialEndEyebrow => 'Tes jours gratuits sont terminés';

  @override
  String courseNextIn(String subject) {
    return 'La suite en $subject';
  }

  @override
  String get courseAnother => 'En choisir un autre';

  @override
  String get pathLabel => 'Chemin';

  @override
  String chaptersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n chapitres',
      one: '1 chapitre',
    );
    return '$_temp0';
  }

  @override
  String pathStepOf(int at, int of) {
    return 'Étape $at sur $of';
  }

  @override
  String get pathNextStep => 'Étape suivante';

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
  String get startReadySilent => 'Désactivé';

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
  String get pathWhole => 'Tout le chemin';

  @override
  String get pathWhereYouAre => 'Revenir là où tu en es';

  @override
  String get pathNextTopic => 'Sujet suivant';

  @override
  String pathTopicOf(int n, int total) {
    return 'Sujet $n sur $total';
  }

  @override
  String get lessonDraft => 'Cette leçon est encore en cours d’écriture.';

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
