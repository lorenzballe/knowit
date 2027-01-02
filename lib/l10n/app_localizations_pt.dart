// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Astute';

  @override
  String get plusName => 'Astute+';

  @override
  String get tabToday => 'Hoje';

  @override
  String get tabExplore => 'Explorar';

  @override
  String get tabProfile => 'Perfil';

  @override
  String couldNotSignInCarryOn(String label) {
    return 'Não foi possível entrar com $label. Podes continuar sem conta.';
  }

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias',
      one: '1 dia',
      zero: '$n dias',
    );
    return '$_temp0';
  }

  @override
  String get freezeKeptStreak => 'Uma proteção salvou a sequência';

  @override
  String countWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'uma',
      '2': 'duas',
      '3': 'três',
      '4': 'quatro',
      '5': 'cinco',
      '6': 'seis',
      '7': 'sete',
      '8': 'oito',
      '9': 'nove',
      '10': 'dez',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String dayTitle(int n) {
    return 'Dia $n';
  }

  @override
  String shelfEyebrow(String word) {
    return 'OS $word DE HOJE';
  }

  @override
  String get tapToFlip => 'TOCA PARA VIRAR';

  @override
  String get shareThisCard => 'Partilhar esta carta';

  @override
  String get removeFromSaved => 'Remover dos guardados';

  @override
  String get saveThisPill => 'Guardar esta carta';

  @override
  String get shareThisPill => 'Partilhar esta carta';

  @override
  String get share => 'Partilhar';

  @override
  String cardOf(int k, int n) {
    return 'Carta $k de $n';
  }

  @override
  String tomorrowsFiveOpenIn(String when) {
    return 'As cinco de amanhã · em $when';
  }

  @override
  String topicOpensTomorrow(String topic, String when) {
    return 'Amanhã: $topic · em $when';
  }

  @override
  String get exploreTodaysBest => 'Explorar o melhor de hoje';

  @override
  String magicUnlock(int days) {
    return 'Experimenta $days dias grátis';
  }

  @override
  String get getPlus => 'Passa para Astute+';

  @override
  String nothingInYet(String subject) {
    return 'Ainda nada em $subject.';
  }

  @override
  String get here => 'esta secção';

  @override
  String get todaysShelf => 'A estante de hoje';

  @override
  String get sameForEveryone => 'Igual para todos, e só hoje';

  @override
  String becauseSitsAtFull(String name) {
    return 'Porque $name está no máximo';
  }

  @override
  String get olderFromTurnedUp => 'Cartas mais antigas dos temas que subiste';

  @override
  String moreOn(String name) {
    return 'Mais sobre $name';
  }

  @override
  String get subjectReadMost => 'O tema de que mais leste';

  @override
  String monthOf(String name) {
    return 'Um mês de $name';
  }

  @override
  String get somewhereToStart => 'Um ponto de partida que não é hoje';

  @override
  String get searchEveryCard => 'Procurar em todas as cartas';

  @override
  String nothingForYet(String query) {
    return 'Ainda nada para «$query».';
  }

  @override
  String matching(int n) {
    return '$n encontrados';
  }

  @override
  String get all => 'Todos';

  @override
  String get theArchive => 'O arquivo';

  @override
  String results(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n resultados',
      one: '1 resultado',
      zero: '$n resultados',
    );
    return '$_temp0';
  }

  @override
  String cardsTapADay(int n) {
    return '$n cartas. Toca num dia para o abrir.';
  }

  @override
  String get whatYouHaveCovered => 'O que já cobriste';

  @override
  String searchNCards(int n) {
    return 'Procurar em $n cartas';
  }

  @override
  String get cancel => 'Cancelar';

  @override
  String nCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas',
      one: '1 carta',
      zero: '$n cartas',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => 'Ontem';

  @override
  String get noPillsMatchFilter =>
      'Nenhuma carta corresponde ainda a esse filtro.';

  @override
  String nothingForTryTopic(String query) {
    return 'Nada para «$query». Tenta um tema.';
  }

  @override
  String get saved => 'Guardados';

  @override
  String get removedFromSaved => 'Removido dos guardados.';

  @override
  String get undo => 'Anular';

  @override
  String get nothingKeptYet => 'Ainda nada guardado';

  @override
  String nInTopic(int n, String topic) {
    return '$n em $topic';
  }

  @override
  String get keepTheOnesYoullUse => 'Guarda os que vais mesmo usar';

  @override
  String get backToTodaysFive => 'Voltar aos cinco de hoje';

  @override
  String get archive => 'Arquivo';

  @override
  String get yourWeek => 'A tua semana';

  @override
  String get nothingThisWeekYet =>
      'Ainda nada esta semana. Cinco cartas começam-na.';

  @override
  String keptDaysOfSeven(int days) {
    return 'Cumprida — $days dias em sete.';
  }

  @override
  String daysOfSevenFiveKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias em sete.',
      one: '1 dia em sete.',
      zero: '$days dias em sete.',
    );
    return '$_temp0 Com cinco, a semana conta.';
  }

  @override
  String get howSureAgainstHowRight => 'Quão seguro, contra quão certo';

  @override
  String get sureAndWrong => 'Seguro, e errado';

  @override
  String get worthGoingBackTo =>
      'Os que vale a pena rever. Errar em algo de que tinhas a certeza é a única forma barata de descobrir o que acreditas de verdade.';

  @override
  String get whereThisIsGoing => 'Para onde isto vai';

  @override
  String ofNRight(int n) {
    return 'de $n certos';
  }

  @override
  String get sayHowSureOnMore =>
      'Diz quão seguro estás em mais alguns e a app diz-te quanto vale essa segurança.';

  @override
  String confidenceOff(int gap) {
    return 'A tua segurança ficou a $gap pontos do que realmente sabias.';
  }

  @override
  String confidenceClosing(int gap, int before) {
    return 'A tua segurança desviou-se $gap pontos, contra $before na semana passada. Está a fechar.';
  }

  @override
  String confidenceOpened(int gap, int before) {
    return 'A tua segurança desviou-se $gap pontos, contra $before na semana passada. Abriu.';
  }

  @override
  String nextRung(String name) {
    return 'A seguir: $name';
  }

  @override
  String youSaidPercentSure(int n) {
    return 'Estavas $n% seguro';
  }

  @override
  String rungName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Dia um',
      'reading': 'A ler',
      'answering': 'A responder',
      'saying_how_sure': 'A dizer quão seguro',
      'calibrated': 'Calibrado',
      'holding': 'A reter',
      'sharp': 'Afiado',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String rungClaim(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': 'Toda a gente começa aqui.',
      'reading': 'O hábito começou.',
      'answering': 'Comprometes-te antes de virar a carta.',
      'saying_how_sure': 'Pões um número no que achas que sabes.',
      'calibrated': 'O que dizes saber, sabes.',
      'holding': 'Fica contigo semanas depois.',
      'sharp': 'Seguro quando deves, e certo quando estás.',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String stepRead(int n) {
    return 'mais $n cartas para ler';
  }

  @override
  String stepAnswer(int n) {
    return 'mais $n cartas para responder';
  }

  @override
  String stepJudge(int n) {
    return 'mais $n respostas com quão seguro estás';
  }

  @override
  String stepHold(int n) {
    return 'mais $n cartas para reter';
  }

  @override
  String stepGap(int gap, int target) {
    return 'a tua segurança desvia-se $gap pontos — $target chega';
  }

  @override
  String stepBeforeJudged(int n) {
    return 'mais $n respostas antes de a app julgar a tua segurança';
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
      'curiosity': 'Curiosidade',
      'observation': 'Observação',
      'method': 'Método',
      'judgement': 'Critério',
      'insight': 'Perspicácia',
      'discernment': 'Discernimento',
      'acumen': 'Sagacidade',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get levelUpTitle => 'Novo nível';

  @override
  String levelUpGain(String skill, String n) {
    return 'O que mais cresceu esta semana: $skill, $n';
  }

  @override
  String levelUpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n respostas até agora.',
      one: '$n resposta até agora.',
    );
    return '$_temp0';
  }

  @override
  String get levelLabel => 'Nível';

  @override
  String levelPointsTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pontos para $level',
      one: '$n ponto para $level',
    );
    return '$_temp0';
  }

  @override
  String levelAnswersTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n respostas para $level',
      one: '$n resposta para $level',
    );
    return '$_temp0';
  }

  @override
  String get levelTop => 'O nível mais alto';

  @override
  String get levelShareTitle => 'Partilha o teu nível';

  @override
  String get signOutQuestion => 'Terminar sessão?';

  @override
  String get signOutBody =>
      'A tua sequência, cartas guardadas e registo ficam na tua conta. Isto apaga-os deste aparelho.';

  @override
  String get deleteAccount => 'Apagar conta';

  @override
  String get deletingAccount => 'A apagar a tua conta…';

  @override
  String get deleteAccountQuestion => 'Apagar a tua conta?';

  @override
  String deleteAccountBody(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'a subscrição gere-se nas definições da App Store.',
      'google':
          'a subscrição gere-se no Google Play, em Pagamentos e subscrições.',
      'other': 'a subscrição gere-se na loja onde a compraste.',
    });
    return 'A tua conta e a cópia de segurança são apagadas para sempre, e este aparelho recomeça do início. Isto não cancela o Astute+: $_temp0';
  }

  @override
  String get deleteAccountConfirm => 'Apagar para sempre';

  @override
  String get accountDeleted => 'A tua conta foi apagada.';

  @override
  String get couldNotDeleteAccount =>
      'Não foi possível apagar a conta. Tenta de novo daqui a pouco.';

  @override
  String get signOut => 'Terminar sessão';

  @override
  String get signedInRecordOnAccount =>
      'Sessão iniciada. A tua sequência e registo estão agora na tua conta.';

  @override
  String couldNotSignInWith(String label) {
    return 'Não foi possível entrar com $label.';
  }

  @override
  String get signInNotAvailableBuild =>
      'Iniciar sessão não está disponível nesta versão.';

  @override
  String get startOverQuestion => 'Começar do zero?';

  @override
  String get startOverBody =>
      'Apaga tudo neste aparelho — sequência, cartas guardadas, respostas, o teu registo de juízos, temas e plano — e reabre a introdução.';

  @override
  String get wipeIt => 'Apagar';

  @override
  String get yourRecord => 'O teu registo';

  @override
  String get profileTodayFive => 'As cinco de hoje';

  @override
  String profileTodayOf(int read, int of) {
    return '$read de $of';
  }

  @override
  String profileTodayToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n por ler',
      one: '1 por ler',
      zero: '$n por ler',
    );
    return '$_temp0';
  }

  @override
  String get profileJourneyScores =>
      'Todas as tuas pontuações, semana a semana';

  @override
  String profileInARowLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dias seguidos',
      one: 'dia seguido',
    );
    return '$_temp0';
  }

  @override
  String get profileWeekTitle => 'Últimos 7 dias';

  @override
  String profileWeekPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'pontos',
      one: 'ponto',
    );
    return '$_temp0';
  }

  @override
  String get appearance => 'Aspeto';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get yourTopics => 'Os teus temas';

  @override
  String get edit => 'Editar';

  @override
  String get howWellYouKnowYourself => 'Quão bem te conheces';

  @override
  String get journeyButtonLine =>
      'O teu nível, as jogadas que continuas a falhar, a tua semana em perguntas';

  @override
  String get isTheGapClosing => 'A diferença está a fechar?';

  @override
  String get movesYouKeepMissing => 'As jogadas que continuas a falhar';

  @override
  String get dailyNudge => 'Lembrete diário';

  @override
  String everyDayAt(String time) {
    return 'Todos os dias às $time';
  }

  @override
  String get yourFivePillsBeforeCoffee =>
      'As tuas 5 cartas, antes do primeiro café.';

  @override
  String get browserOnlySpeaksOpen =>
      'Um navegador só fala enquanto está aberto, por isso isto precisa da versão para telemóvel.';

  @override
  String get nudgeOff => 'Lembrete desligado.';

  @override
  String nudgeOnEveryDayAt(String time) {
    return 'Lembrete ligado, todos os dias às $time.';
  }

  @override
  String get nudgeOnSystemSaidNo =>
      'Lembrete ligado, mas o sistema recusou. Ativa as notificações do Astute nas definições.';

  @override
  String get nudgeOnNeedsPhone =>
      'Lembrete ligado. A entrega precisa da versão para telemóvel.';

  @override
  String savedN(int n) {
    return 'Guardados · $n';
  }

  @override
  String get yourCards => 'As tuas cartas';

  @override
  String get emptyLikedHint => 'Mantém premida uma carta de que gostes';

  @override
  String get emptySavedHint => 'Toca no marcador de uma carta';

  @override
  String get lastSevenDays => 'Últimos 7 dias';

  @override
  String get accountSection => 'Conta';

  @override
  String get aboutSection => 'Sobre';

  @override
  String get manageSubscription => 'Gerir subscrição';

  @override
  String get howPillsAreWritten => 'Como escrevemos as cartas';

  @override
  String get howTitle => 'Cada carta aqui é escrita por um modelo de IA.';

  @override
  String get howIntro =>
      'Preferimos dizê-lo logo de início a que o descubras sozinho. É assim que uma carta chega até ti.';

  @override
  String get howStep1Title => 'Escrita com IA';

  @override
  String get howStep1Line =>
      'Cada carta segue uma só instrução: uma pergunta que vale a pena, uma resposta que diz porquê e uma jogada que podes voltar a usar.';

  @override
  String get howStep2Title => 'Com as suas fontes, e lida por um crítico';

  @override
  String get howStep2Line =>
      'Cada carta diz de onde vêm os seus factos, e três em cada quatro levam ao original com um toque, para que possas verificar por ti. A maioria é lida por um segundo modelo que faz de crítico, e o que ele não consegue confirmar vai para uma lista que uma pessoa verifica. Essa lista ainda não está vazia.';

  @override
  String get howStep3Title => 'Cinco, distribuídas cada manhã';

  @override
  String get howStep3Line =>
      'Dos temas que escolheste, cartas que ainda não leste. Uma que acertaste volta mais tarde, para ver se ficou.';

  @override
  String get howStep4Title => 'Mantida honesta pelos leitores';

  @override
  String get howStep4Line =>
      'Quando leitores suficientes dizem que uma carta está errada, deixa de ser distribuída até uma pessoa a verificar.';

  @override
  String get howReportTitle => 'Encontraste um erro?';

  @override
  String get howReportLine =>
      'Toca na bandeirinha ao lado da fonte de uma carta para a denunciar.';

  @override
  String get howFoot =>
      'Lemos todos os avisos, e preferimos corrigir uma carta a defendê-la.';

  @override
  String get howCoverCredit =>
      'Capas dos livros via Open Library, © das respetivas editoras.';

  @override
  String get signingIn => 'A entrar…';

  @override
  String get signInWithApple => 'Entrar com a Apple';

  @override
  String get signInWithGoogle => 'Entrar com o Google';

  @override
  String acrossNAnswersHowSure(int n) {
    return 'Em $n respostas disseste quão seguro estavas. Foi assim que correu.';
  }

  @override
  String get perfectlyCalibratedLine =>
      'Uma pessoa perfeitamente calibrada acerta 70% das vezes quando diz 70%.';

  @override
  String get notEnoughAnswersYet => 'Ainda não há respostas suficientes';

  @override
  String get confidenceMatchesAccuracy =>
      'A tua segurança corresponde à tua precisão';

  @override
  String overconfidentBy(int points) {
    return 'Estás seguro a mais em $points pontos';
  }

  @override
  String underconfidentBy(int points) {
    return 'Estás seguro a menos em $points pontos';
  }

  @override
  String saidPercent(int n) {
    return 'Disseste $n%';
  }

  @override
  String rightPercentOf(int pct, int right, int count) {
    return 'certo $pct% ($right de $count)';
  }

  @override
  String moreOfThisToCome(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'mais $n contextos por vir',
      one: 'mais 1 contexto por vir',
      zero: 'mais $n contextos por vir',
    );
    return '$_temp0';
  }

  @override
  String get seeEveryPrincipleWithPlus =>
      'Vê todos os princípios com o Astute plus';

  @override
  String moreBeingTracked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'mais $n a ser seguidos',
      one: 'mais 1 a ser seguido',
      zero: 'mais $n a ser seguidos',
    );
    return '$_temp0';
  }

  @override
  String get shareMyRecord => 'Partilhar o meu registo';

  @override
  String lastCallsAgainstFirst(int n) {
    return 'As tuas últimas $n respostas, contra as primeiras $n';
  }

  @override
  String closedByPoints(int n) {
    return 'Fechou $n pontos';
  }

  @override
  String openedByPoints(int n) {
    return 'Abriu $n pontos';
  }

  @override
  String get holdingSteady => 'Estável';

  @override
  String get measurementRunningPlus =>
      'A medição está a decorrer. O Astute+ mostra-te para onde vai.';

  @override
  String firstN(int n) {
    return 'Primeiras $n';
  }

  @override
  String lastN(int n) {
    return 'Últimas $n';
  }

  @override
  String get trackingMoreClosely =>
      'A tua segurança acompanha a tua precisão mais de perto do que antes.';

  @override
  String get distanceHasGrown =>
      'A distância cresceu. Vale a pena abrandar antes de te comprometeres.';

  @override
  String get noRealMovementYet =>
      'Ainda sem movimento real. Isto leva semanas, não dias.';

  @override
  String get seeWhichWay => 'VER PARA ONDE';

  @override
  String get spotOn => 'certinho';

  @override
  String pointsOver(int n) {
    return '$n a mais';
  }

  @override
  String pointsUnder(int n) {
    return '$n a menos';
  }

  @override
  String get plusNameCaps => 'ASTUTE+';

  @override
  String trialDaysFree(int days) {
    return '$days dias grátis';
  }

  @override
  String get seeThePlans => 'Ver os planos';

  @override
  String get recordStartsToday => 'O teu registo começa hoje.';

  @override
  String dayWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dias',
      one: 'dia',
    );
    return '$_temp0';
  }

  @override
  String pillReadWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'cartas lidas',
      one: 'carta lida',
    );
    return '$_temp0';
  }

  @override
  String nPillsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas lidas',
      one: '1 carta lida',
      zero: '$n cartas lidas',
    );
    return '$_temp0';
  }

  @override
  String nWeeksKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n semanas cumpridas',
      one: '1 semana cumprida',
      zero: '$n semanas cumpridas',
    );
    return '$_temp0';
  }

  @override
  String nComingBack(int n) {
    return '$n a voltar';
  }

  @override
  String nFreezesInHand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n proteções disponíveis',
      one: '1 proteção disponível',
      zero: '$n proteções disponíveis',
    );
    return '$_temp0';
  }

  @override
  String get freePlan => 'Plano gratuito';

  @override
  String get welcomeBack => 'Bem-vindo de volta';

  @override
  String get comebackTitle => 'Que bom ver-te outra vez.';

  @override
  String get comebackStillYours => 'Continua a ser teu';

  @override
  String bestStreakStillRecord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias continuam a ser',
      one: 'Um dia continua a ser',
    );
    return '$_temp0 o teu recorde. Lê as cinco de hoje e o contador recomeça do um.';
  }

  @override
  String stillMostKeptTopic(String topic) {
    return '$topic continua a ser o tema que mais guardas';
  }

  @override
  String cardsDueBackToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas que acertaste voltam hoje',
      one: '1 carta que acertaste volta hoje',
      zero: '$n cartas que acertaste voltam hoje',
    );
    return '$_temp0';
  }

  @override
  String get startAgainWithTodaysFive => 'Recomeçar com as cinco de hoje';

  @override
  String moveMyReminderTo(String time) {
    return 'Mudar o meu lembrete para as $time';
  }

  @override
  String dailyNudgeMovedTo(String time) {
    return 'Lembrete diário mudado para as $time.';
  }

  @override
  String get reminderAskTitle => 'A que horas queres o lembrete?';

  @override
  String get reminderAskLine =>
      'Uma notificação por dia, com uma pergunta das tuas cartas.';

  @override
  String get reminderAskTrialLine =>
      'Vamos avisar-te dois dias antes de o período de teste terminar.';

  @override
  String get reminderAskMorning => 'De manhã';

  @override
  String get reminderAskLunch => 'Ao almoço';

  @override
  String get reminderAskEvening => 'Ao fim do dia';

  @override
  String get reminderAskOther => 'Outra hora';

  @override
  String get reminderAskPick => 'Tu escolhes';

  @override
  String get reminderAskUsual => 'Quando costumas ler';

  @override
  String get reminderAskYes => 'Lembra-me';

  @override
  String get reminderAskNotNow => 'Agora não';

  @override
  String get placeAskTitle => 'Cartas sobre o sítio onde vives';

  @override
  String get placeAskLine =>
      'De vez em quando, o Astute vai dar-te uma carta sobre o sítio onde vives — a sua história, a sua ciência, as suas surpresas.';

  @override
  String get placeOnlyCity =>
      'Só guardamos a tua cidade, nunca a tua localização exata.';

  @override
  String get placeAskPreviewLine => 'Perto de ti · Módena';

  @override
  String get placeAskPreviewQuestion => 'A Ghirlandina está inclinada. Quanto?';

  @override
  String get placeAskYes => 'Usar a minha localização';

  @override
  String get placeAskNotNow => 'Agora não';

  @override
  String get placeRowTitle => 'Onde vives';

  @override
  String get placeRowOff => 'Desligado';

  @override
  String get placeRowOffLine =>
      'Liga para receberes cartas sobre o sítio onde vives.';

  @override
  String get placeSwitchOn => 'Ligar';

  @override
  String get placeUseNow => 'Usar a minha localização agora';

  @override
  String get placeRemove => 'Remover';

  @override
  String placeSetTo(String place) {
    return 'Onde vives: $place';
  }

  @override
  String get placeRemoved => 'Removido. O Astute já não guarda onde vives.';

  @override
  String get placeNotFound =>
      'Agora não foi possível saber onde estás. O Astute volta a tentar noutro dia.';

  @override
  String get placeDeniedNote =>
      'Não faz mal. Podes ligar quando quiseres no Perfil.';

  @override
  String get placeServicesOff =>
      'A localização está desligada neste telemóvel. Liga-a nas definições e tenta de novo.';

  @override
  String get placeNotHere => 'Este dispositivo não consegue dizer onde estás.';

  @override
  String get notifSettingsTitle => 'Notificações desligadas para o Astute';

  @override
  String get notifSettingsBody =>
      'O telemóvel só pergunta uma vez. Permite as notificações nas definições e as tuas cinco chegam todos os dias.';

  @override
  String get placeSettingsTitle => 'Localização desligada para o Astute';

  @override
  String get placeSettingsBody =>
      'Para receberes cartas sobre o sítio onde vives, permite que o Astute use a localização nas definições. Só guardamos a tua cidade.';

  @override
  String get placeSettingsOpen => 'Abrir definições';

  @override
  String trialWarningTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'O teu período de teste do Astute+ termina daqui a $days dias.',
      one: 'O teu período de teste do Astute+ termina amanhã.',
      zero: 'O teu período de teste do Astute+ termina hoje.',
    );
    return '$_temp0';
  }

  @override
  String trialWarningBody(String date, String price, String path) {
    return 'A $date começa o teu ano de subscrição, por $price. Para continuar, não tens de fazer nada. Para cancelar: $path.';
  }

  @override
  String trialEndsNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'O teu período de teste termina daqui a $days dias',
      one: 'O teu período de teste termina amanhã',
      zero: 'O teu período de teste termina hoje',
    );
    return '$_temp0';
  }

  @override
  String get trialNoticeManage => 'Gerir';

  @override
  String subjectsInTheMix(int n, int total) {
    return '$n de $total temas na mistura';
  }

  @override
  String get mixLeaveOut => 'Tirar';

  @override
  String get mixPutBack => 'Voltar a pôr';

  @override
  String get lovesTitle => 'Escolhe os três de que mais gostas';

  @override
  String get lovesLine => 'Podes mudá-los quando quiseres no Perfil.';

  @override
  String lovesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n de 3',
      zero: 'Toca em até três',
    );
    return '$_temp0';
  }

  @override
  String get skipsTitle => 'Quer pular algum?';

  @override
  String skipsFull(int n) {
    return 'No máximo $n: toca num para o trazer de volta.';
  }

  @override
  String get lovesFull => 'No máximo três: toca num para o tirar.';

  @override
  String get lovesProfileTitle => 'Temas de que mais gostas';

  @override
  String get lovesProfileNone =>
      'Nenhum por agora. Escolhe até três e vão aparecer mais vezes.';

  @override
  String get lovesEditLine => 'Até três. Aparecem mais vezes nas tuas cinco.';

  @override
  String get next => 'Seguinte';

  @override
  String get whatShouldWeTalkAbout => 'De que falamos?';

  @override
  String get fivePillsADayPick =>
      'Cinco cartas por dia, novas cada manhã. Escolhe os temas que queres na mistura — podes mudá-los depois.';

  @override
  String startWithNTopics(int n) {
    return 'Começar com $n temas';
  }

  @override
  String saveNTopics(int n) {
    return 'Guardar $n temas';
  }

  @override
  String pickAtLeastN(int n) {
    return 'Escolhe pelo menos $n';
  }

  @override
  String get swipeToSeeMore => 'Desliza para ver mais';

  @override
  String get introFiveTitle => 'Cinco cartas por dia';

  @override
  String get introFiveLine =>
      'Respondes, dizes quão certo estás e descobres se tinhas razão.';

  @override
  String get introSureTitle => 'Diz a tua certeza';

  @override
  String get introSureLine =>
      'O Astute mostra-te quantas vezes acertas quando tens essa certeza.';

  @override
  String get introSourceTitle => 'Cada carta cita a sua fonte';

  @override
  String get introSourceLine =>
      'As cartas são escritas com IA. É assim que as verificamos.';

  @override
  String get tagline =>
      'Percebe o porquê das coisas e até que ponto podes confiar no que sabes';

  @override
  String get continueWithApple => 'Continuar com a Apple';

  @override
  String get continueWithGoogle => 'Continuar com o Google';

  @override
  String get startReading => 'Começar';

  @override
  String get haveAnAccount => 'Já tens conta?';

  @override
  String get signInLink => 'Iniciar sessão';

  @override
  String get signInWelcomeTitle => 'Bem-vindo de volta';

  @override
  String get signInWelcomeLine =>
      'Inicia sessão e a tua sequência, as tuas cartas guardadas e o teu registo voltam contigo.';

  @override
  String get keepStreakOnNewPhone =>
      'Leva a tua sequência para um telemóvel novo';

  @override
  String get keepStreakTitle => 'Não percas a tua sequência';

  @override
  String get keepStreakLine =>
      'Inicia sessão e um telemóvel novo continua onde este fica: a tua sequência, as tuas cartas guardadas, o teu registo.';

  @override
  String get signInNotNow => 'Agora não';

  @override
  String subjectName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'thinking': 'Pensamento',
      'science': 'Ciência',
      'maths': 'Matemática',
      'space': 'Espaço',
      'psychology': 'Psicologia',
      'economics': 'Economia',
      'technology': 'Tecnologia',
      'history': 'História',
      'human_body': 'Corpo humano',
      'philosophy': 'Filosofia',
      'pop_culture': 'Cultura pop',
      'nature': 'Natureza',
      'language': 'Linguagem',
      'weird_facts': 'Curiosidades',
      'sport': 'Desporto',
      'cinema': 'Cinema',
      'music': 'Música',
      'art': 'Arte',
      'medicine': 'Medicina',
      'food': 'Comida',
      'life': 'Vida',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get cardsInEnglishNote =>
      'Por agora, as cartas estão em inglês; a app fala a tua língua.';

  @override
  String termsLine(String terms, String privacy) {
    return 'Ao continuares aceitas os nossos $terms e a $privacy';
  }

  @override
  String get termsLineTerms => 'Termos de Utilização';

  @override
  String get termsLinePrivacy => 'Política de Privacidade';

  @override
  String get skip => 'Saltar';

  @override
  String get barMoveCaps => 'PARA LEVAR CONTIGO';

  @override
  String get widgetFootPlain => 'Cinco cartas, dois minutos.';

  @override
  String widgetFootStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias seguidos',
      one: '1 dia seguido',
      zero: '$n dias seguidos',
    );
    return '$_temp0';
  }

  @override
  String get widgetFootDone => 'Feito por hoje';

  @override
  String get widgetStreakStart =>
      'Lê as cinco de hoje para começar uma sequência.';

  @override
  String get widgetFiveTitle => 'As cinco de hoje';

  @override
  String widgetFiveRead(int n) {
    return '$n de 5 lidas';
  }

  @override
  String get widgetFiveDone => 'As cinco, lidas';

  @override
  String get widgetFiveWaiting => 'Esperam-te cinco cartas novas';

  @override
  String get widgetShelfTitle => 'Explorar';

  @override
  String get widgetShelfFrom => 'De Explorar';

  @override
  String get dayStreakCaps => 'DIAS SEGUIDOS';

  @override
  String sourceLabel(String source) {
    return 'Fonte · $source';
  }

  @override
  String sourceLabelKind(String kind, String source) {
    return '$kind · $source';
  }

  @override
  String deeperFootLabel(String source) {
    return 'Aprofundar. Fonte: $source';
  }

  @override
  String get sourceKindPaper => 'Estudo';

  @override
  String get sourceKindBook => 'Livro';

  @override
  String get sourceKindInstitution => 'Instituição';

  @override
  String get sourceKindDocument => 'Documento';

  @override
  String get sourceKindData => 'Dados';

  @override
  String get sourceKindReference => 'Obra de referência';

  @override
  String get sourceKindNews => 'Jornal';

  @override
  String get sourceKindCompany => 'Fonte da empresa';

  @override
  String get sourceKindStandard => 'Norma técnica';

  @override
  String get sourceKindArithmetic => 'Cálculo';

  @override
  String get plusIsActive => 'ASTUTE+ ESTÁ ATIVO';

  @override
  String tryFreeThen(int days, String price, String suffix) {
    return '$days dias grátis, depois $price$suffix';
  }

  @override
  String subscribeFor(String price, String suffix) {
    return 'Subscrever por $price$suffix';
  }

  @override
  String get paywallRecordTitle => 'Vê quanto sabes de verdade.';

  @override
  String get paywallRecordMark => 'de verdade.';

  @override
  String get paywallRecordLine =>
      'Quão certo estás contra quanto acertas, semana a semana.';

  @override
  String paywallRecordOver(int sure, int right) {
    return 'Dizes ter $sure% de certeza. Acertas $right%. O Astute+ mostra se a distância diminui.';
  }

  @override
  String paywallRecordUnder(int sure, int right) {
    return 'Dizes ter $sure% de certeza. Acertas $right%: sabes mais do que pensas.';
  }

  @override
  String paywallRecordEven(int sure, int right) {
    return 'Dizes ter $sure% de certeza. Acertas $right%: quase igual. O Astute+ mostra se se mantém.';
  }

  @override
  String get paywallOutcomeTitle => 'Que ninguém te engane.';

  @override
  String get paywallOutcomeMark => 'engane.';

  @override
  String get paywallOutcomeLine =>
      'Cinco escolhidas para ti. As que falhas voltam.';

  @override
  String get paywallFiveTitle => 'As cinco, tuas.';

  @override
  String get paywallFiveMark => 'tuas.';

  @override
  String get paywallReadTitle => 'O que leste, dia a dia.';

  @override
  String get paywallReadMark => 'dia a dia.';

  @override
  String get paywallReadLine =>
      'Grátis, os últimos sete dias. Com Astute+, todos.';

  @override
  String get perkGapTitle => 'A distância, semana a semana';

  @override
  String get perkGapLine =>
      'A tua viagem, semana a semana: certeza contra acerto, e as jogadas que continuas a falhar.';

  @override
  String get perkOwnFiveTitle => 'As cinco, escolhidas para ti';

  @override
  String get perkOwnFiveLine =>
      'Todos os dias, ao teu nível, e as que falhas voltam.';

  @override
  String get perkReadTitle => 'Todos os dias que leste';

  @override
  String get perkReadLine =>
      'Os teus últimos dias, cada um com as suas cinco cartas, prontos a reabrir.';

  @override
  String get perkAskTitle => 'Uma IA explica-te cada carta, em português';

  @override
  String get perkAskLine => 'Depois põe-te à prova com um caso novo.';

  @override
  String get perkCoachTitle => 'Uma nota sobre ti, todas as semanas';

  @override
  String get perkCoachLine =>
      'Tu pedes, a IA escreve: onde erras e o que treinar.';

  @override
  String get threeTitle => 'As três de hoje';

  @override
  String threeStep(int n, int total) {
    return '$n de $total';
  }

  @override
  String get threeSame => 'As mesmas três para todos hoje. Cerca de um minuto.';

  @override
  String threeYouSaid(String guess) {
    return 'Disseste $guess.';
  }

  @override
  String threePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n pontos',
      one: '+1 ponto',
      zero: 'Nenhum ponto',
    );
    return '$_temp0';
  }

  @override
  String get threeNext => 'Seguinte';

  @override
  String get threeSeeScore => 'Ver a pontuação';

  @override
  String get threeDone => 'As três de hoje · feito';

  @override
  String get threeYou => 'Tu';

  @override
  String whyMissing(String move) {
    return 'Um raciocínio que te escapa: $move';
  }

  @override
  String whyMoveAgain(String move) {
    return '$move, de volta num caso novo';
  }

  @override
  String get whyAgain => 'De volta para um segundo olhar';

  @override
  String whyGoal(String goal) {
    return 'Para o teu objetivo: $goal';
  }

  @override
  String whyLiked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Como $n cartas de que gostaste',
      one: 'Como uma carta de que gostaste',
    );
    return '$_temp0';
  }

  @override
  String whyHard(String subject) {
    return 'Uma difícil: em $subject és forte';
  }

  @override
  String whyLevel(String subject) {
    return 'Ao teu nível em $subject';
  }

  @override
  String whyGentle(String subject) {
    return 'Uma entrada fácil em $subject';
  }

  @override
  String whyYourSubject(String subject) {
    return 'De $subject, um dos teus temas';
  }

  @override
  String get whyRandom => 'Tirada ao acaso dos teus temas';

  @override
  String get whyTitle => 'Porquê esta carta';

  @override
  String whyTrains(String move) {
    return 'Treina: $move';
  }

  @override
  String whyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Encontraste-o $n vezes.',
      one: 'Encontraste-o uma vez.',
    );
    return '$_temp0';
  }

  @override
  String whyRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Certa $n vezes.',
      one: 'Certa uma vez.',
      zero: 'Ainda nenhuma certa.',
    );
    return '$_temp0';
  }

  @override
  String whyLevelRow(String subject) {
    return 'O teu nível em $subject';
  }

  @override
  String whyLevelWord(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'starting': 'A começar',
      'some': 'A caminho',
      'strong': 'Forte',
      'other': 'A caminho',
    });
    return '$_temp0';
  }

  @override
  String get whyLastMetRow => 'Última vez com este raciocínio';

  @override
  String whyDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Há $n dias',
      one: 'Ontem',
      zero: 'Hoje',
    );
    return '$_temp0';
  }

  @override
  String get whyGoalRow => 'O teu objetivo';

  @override
  String get whyLikedRow => 'Cartas parecidas de que gostaste';

  @override
  String get whyRandomLine =>
      'No plano gratuito, parte de cada dia é tirada ao acaso dos temas que escolheste.';

  @override
  String get whyPlusLine =>
      'Com o Astute+, as cinco são escolhidas para ti: ao teu nível, ao teu gosto, e os raciocínios que te escapam voltam.';

  @override
  String get whyMakeMine => 'As cinco para mim';

  @override
  String get whyMore => 'Mais como esta';

  @override
  String get whyMoreDone => 'Anotado: mais como esta';

  @override
  String get whyLess => 'Menos';

  @override
  String get whyTune => 'Ajustar a tua mistura';

  @override
  String get searchTry => 'Experimenta';

  @override
  String get searchByNeed => 'Por necessidade';

  @override
  String get searchByKind => 'Por tipo';

  @override
  String kindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'play': 'Para jogar',
      'quiz': 'Quizzes',
      'estimate': 'Estimativas',
      'debate': 'Debates',
      'quick': 'Leituras rápidas',
      'other': 'Cartas',
    });
    return '$_temp0';
  }

  @override
  String kindCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas',
      one: '1 carta',
      zero: '$n cartas',
    );
    return '$_temp0';
  }

  @override
  String get areaUsefulFor => 'Serve-te para';

  @override
  String areaPaths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cursos · dez cartas cada',
      one: 'Um curso · dez cartas',
    );
    return '$_temp0';
  }

  @override
  String get areaMoves => 'Os raciocínios que treinas aqui';

  @override
  String get areaMoreCards => 'Mais cartas para isto';

  @override
  String get pathKicker => 'Curso';

  @override
  String pathMeta(String subject, int n, int minutes) {
    return '$subject · $n cartas · cerca de $minutes min';
  }

  @override
  String pathPartOf(int part, int parts) {
    return 'Nível $part de $parts';
  }

  @override
  String pathTrains(String moves) {
    return 'Treina: $moves';
  }

  @override
  String pathReadOf(int n, int total) {
    return '$n de $total lidas';
  }

  @override
  String get pathFreeTag => 'Grátis';

  @override
  String get pathStart => 'Começar o curso';

  @override
  String pathContinueAt(int n) {
    return 'Continuar · carta $n';
  }

  @override
  String get pathContinue => 'Continuar';

  @override
  String get notesTitle => 'Notas';

  @override
  String get noteYours => 'A tua nota';

  @override
  String get noteAdd => 'Adicionar uma nota';

  @override
  String get noteEdit => 'Editar';

  @override
  String get noteSave => 'Guardar';

  @override
  String get noteDelete => 'Apagar a nota';

  @override
  String get noteHint => 'O que queres lembrar desta carta?';

  @override
  String get notesEmpty =>
      'Ainda não tens notas. Abre uma carta que guardaste e escreve o que queres lembrar.';

  @override
  String get pathUnlock => 'Desbloquear todos os cursos';

  @override
  String get pathFreeLine =>
      'As duas primeiras cartas de cada curso são grátis.';

  @override
  String pathNextPart(int n) {
    return 'Nível $n: mais a fundo';
  }

  @override
  String pathDeeperLine(int n) {
    return 'Mais $n cartas do mesmo tema, mais difíceis.';
  }

  @override
  String get pathAgain => 'Ler outra vez';

  @override
  String get subjectKicker => 'Tema';

  @override
  String subjectReadOf(int n, int total) {
    return '$n de $total cartas lidas';
  }

  @override
  String subjectRight(int right, int answered) {
    return '$right certas de $answered respondidas';
  }

  @override
  String subjectToNext(int n, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n respostas certas até ao nível $level',
      one: 'Uma resposta certa até ao nível $level',
    );
    return '$_temp0';
  }

  @override
  String get subjectLevel => 'Nível';

  @override
  String subjectInside(String subject) {
    return 'Dentro de $subject';
  }

  @override
  String get journeySubjectsTap => 'Toca num tema para ver a sua página.';

  @override
  String moveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Taxas de base',
      'survivorship': 'Sobreviventes',
      'regression': 'Regressão à média',
      'confirmation': 'Confirmação',
      'anchoring': 'Ancoragem',
      'sampling': 'Amostra',
      'confounding': 'Fatores de confusão',
      'counterfactual': 'Comparado com quê',
      'multipleComparisons': 'Muitas tentativas',
      'availability': 'Disponibilidade',
      'sunkCost': 'Custos irrecuperáveis',
      'conjunction': 'Conjunção',
      'conditional': 'Probabilidade condicional',
      'independence': 'Independência',
      'coincidence': 'Coincidências',
      'exponential': 'Crescimento exponencial',
      'reflection': 'A resposta rápida',
      'simpson': 'Agregados',
      'estimation': 'Estimativa',
      'computation': 'Fazer as contas',
      'other': 'Raciocínio',
    });
    return '$_temp0';
  }

  @override
  String moveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate':
          'A precisão de um teste não é a probabilidade de te dizer respeito',
      'survivorship': 'Os dados que tens são os que sobreviveram',
      'regression': 'Os extremos voltam sozinhos para trás',
      'confirmation': 'Procurar um sim não é um teste',
      'anchoring': 'O primeiro número dito mexe com todos os seguintes',
      'sampling': 'Quem entra na amostra decide o que ela pode dizer',
      'confounding': 'Talvez outra coisa cause as duas',
      'counterfactual': 'Uma mudança não diz nada sem comparação',
      'multipleComparisons': 'Testa coisas suficientes e uma passa',
      'availability': 'Fácil de imaginar não é o mesmo que frequente',
      'sunkCost': 'Gasto está gasto: só se decide sobre o que resta',
      'conjunction':
          'Os detalhes tornam uma história mais credível e menos provável',
      'conditional': 'O que te dizem muda as probabilidades',
      'independence': 'O acaso não tem memória',
      'coincidence': 'As coisas raras são comuns quando há muitas tentativas',
      'exponential': 'Ninguém tem intuição para duplicações',
      'reflection': 'A resposta que chega primeiro é a que se deve verificar',
      'simpson': 'Um todo pode inclinar-se para onde nenhuma parte se inclina',
      'estimation': 'Divide o impossível em coisas que podes estimar',
      'computation': 'Um problema que consegues mesmo acabar',
      'other': 'Raciocínio',
    });
    return '$_temp0';
  }

  @override
  String get threeSend => 'Enviar';

  @override
  String get threeWhy => 'Ver o porquê';

  @override
  String threeYesterday(int score) {
    return 'As três de ontem: $score de 300.';
  }

  @override
  String get fiveTitle => 'O desafio de hoje';

  @override
  String get fiveSame =>
      'As mesmas cinco para todos hoje. Cerca de dois minutos.';

  @override
  String get fiveDone => 'O desafio de hoje · feito';

  @override
  String dailyOf(int max) {
    return 'de $max';
  }

  @override
  String dailyPickRight(String answer) {
    return 'Certa: $answer';
  }

  @override
  String dailyPickWrong(String answer) {
    return 'Não exatamente. Certa: $answer';
  }

  @override
  String dailyYourPick(String answer) {
    return 'A tua: $answer';
  }

  @override
  String dailyBetter(int pct, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Melhor do que $pct% dos $n jogadores de hoje.',
    );
    return '$_temp0';
  }

  @override
  String dailyPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Até agora, $n jogadores hoje.',
      one: 'Até agora, 1 jogador hoje.',
      zero: 'Até agora, $n jogadores hoje.',
    );
    return '$_temp0';
  }

  @override
  String dailyFirst(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Entre os primeiros $n a jogar hoje: ainda são poucos para comparar.',
      one: 'O primeiro a jogar hoje: ainda são poucos para comparar.',
    );
    return '$_temp0';
  }

  @override
  String get dailyCounting => 'A contar os jogadores de hoje…';

  @override
  String dailyAverage(int right, int total, String avg) {
    return 'Acertaste $right de $total. Nestas, os leitores acertam $avg em média.';
  }

  @override
  String get dailyUncounted =>
      'Agora não é possível contar os jogadores de hoje.';

  @override
  String get dailyEach => 'Pergunta a pergunta';

  @override
  String dailyItemRight(int pct) {
    return '$pct% dos jogadores de hoje acertaram';
  }

  @override
  String dailyItemGuess(String guess) {
    return 'Estimativa média de hoje: $guess';
  }

  @override
  String get dailyItemFew => 'Ainda há poucas respostas para comparar';

  @override
  String fiveYesterday(int score) {
    return 'As cinco de ontem: $score de 500.';
  }

  @override
  String fiveShareHead(String date) {
    return 'Astute · O desafio de hoje · $date';
  }

  @override
  String fiveChallengeLine(int right) {
    return 'Acertei $right das cinco de hoje no Astute. Consegues bater-me?';
  }

  @override
  String get fiveChallengeAll =>
      'Acertei as cinco de hoje no Astute. Consegues igualar?';

  @override
  String get fiveChallengeInvite =>
      'O desafio de hoje no Astute. Quantas acertas?';

  @override
  String threeShareHeadIn(String subject, String date) {
    return 'Astute · As três de hoje · $subject · $date';
  }

  @override
  String dailyShareScore(int score, int max, int day) {
    return '$score de $max · dia $day';
  }

  @override
  String dailyShareScoreAlone(int score, int max) {
    return '$score de $max';
  }

  @override
  String get skillsTitle => 'O que aprender';

  @override
  String get skillsTitleMark => 'aprender';

  @override
  String get skillsLine =>
      'Cada resposta mexe na pontuação. As que treinam o que escolheres têm a sua marca.';

  @override
  String get skillsDone => 'Feito';

  @override
  String get skillsFocus => 'EM FOCO';

  @override
  String get skillMarkKicker => 'ESTA CARTA TREINA';

  @override
  String skillMarkLabel(String skill) {
    return 'Treina $skill';
  }

  @override
  String get skillMarkBody =>
      'Uma das competências que puseste em foco. Cada resposta numa carta como esta mexe na tua pontuação.';

  @override
  String get skillMarkOpen => 'Ver esta competência';

  @override
  String get trainingTitle => 'O teu treino';

  @override
  String get trainingLine =>
      'Cada resposta mexe na tua pontuação, e uma carta difícil acertada é a que mais conta. Não há teto.';

  @override
  String get trainingOthers => 'As outras';

  @override
  String get trainingEmpty =>
      'Escolhe em que queres melhorar. Cada resposta numa carta que o treina mexe na tua pontuação, e a carta tem a sua marca.';

  @override
  String get trainingPick => 'Escolher competências';

  @override
  String trainingMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'e mais $n',
      one: 'e mais 1',
      zero: 'e mais $n',
    );
    return '$_temp0';
  }

  @override
  String get aimTitle => 'Onde queres ver mais claro?';

  @override
  String get aimLine =>
      'Escolhe um. Todos os dias há cartas para isso, e podes mudá-lo quando quiseres.';

  @override
  String aimWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas para isto esta semana',
      one: '1 carta para isto esta semana',
      zero: 'Nenhuma carta para isto esta semana',
    );
    return '$_temp0';
  }

  @override
  String answersRightOf(int right, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right certas em $n',
      one: '1 certa em $n',
    );
    return '$_temp0';
  }

  @override
  String get aimOpen => 'Tudo para este objetivo';

  @override
  String get aimPlus =>
      'Com o Astute+: todos os cursos disto, e cada semana uma nota sobre onde erras.';

  @override
  String get aimNone =>
      'Escolhe onde queres ver mais claro: todos os dias haverá cartas para isso.';

  @override
  String get aimPick => 'Escolher objetivo';

  @override
  String get strengthsTitle => 'Onde és forte';

  @override
  String get strengthsLine =>
      'Dizem-no as tuas respostas, não uma escolha: onde acertas mais e onde falhas.';

  @override
  String strengthsFew(String skills) {
    return 'Ainda poucas respostas: $skills.';
  }

  @override
  String strengthsPractice(String skill) {
    return 'Pratica $skill';
  }

  @override
  String get strengthsBest => 'O teu ponto forte';

  @override
  String get strengthsWeak => 'Onde falhas mais';

  @override
  String get strengthsLocked => 'Onde falhas mais, e o resto, com o Astute+.';

  @override
  String get strengthsEmpty =>
      'Mais algumas respostas e verás aqui onde és forte.';

  @override
  String get readTitle => 'Onde já vês claro';

  @override
  String get readBlind => 'O teu ponto cego';

  @override
  String get readLocked =>
      'Cinco cartas sobre o teu ponto cego, e o teu perfil inteiro, com o Astute+.';

  @override
  String get readEmpty =>
      'Mais algumas respostas e verás aqui onde vês claro e onde não.';

  @override
  String get readNoAim =>
      'Escolhe acima onde queres ver mais claro: as tuas respostas vão dizer-te onde já vês.';

  @override
  String get readLine =>
      'As competências que este objetivo pede, lidas nas tuas respostas: onde vês claro, e o teu ponto cego.';

  @override
  String get readOthers => 'O resto do teu perfil';

  @override
  String get focusTitle => 'O foco da semana';

  @override
  String get focusFromGoal =>
      'Escolhido a partir do teu objetivo: cada semana uma competência diferente.';

  @override
  String get focusFromMisses =>
      'Escolhido a partir das tuas respostas: onde falhas mais.';

  @override
  String get focusLine =>
      'As cartas que o treinam têm a sua marca. No domingo, como correu a semana.';

  @override
  String focusLast(String skill) {
    return 'Na semana passada: $skill';
  }

  @override
  String focusNext(String skill) {
    return 'A partir de segunda: $skill';
  }

  @override
  String get focusResult => 'Como correu a semana';

  @override
  String get focusPlus =>
      'Com o Astute+, o foco é escolhido pelas tuas respostas: onde falhas mais.';

  @override
  String get focusMarkBody =>
      'Esta semana treinas esta competência: as cartas que a treinam têm esta marca. No domingo vês como correu.';

  @override
  String focusShelf(String skill) {
    return 'Foco da semana: $skill';
  }

  @override
  String get focusShelfLine => 'Cartas que o treinam, ainda por ler.';

  @override
  String get focusOpen => 'A tua semana';

  @override
  String get scoreTitle => 'Pontuação Astute';

  @override
  String scoreWeek(String n) {
    return '$n esta semana';
  }

  @override
  String get scoreStart => 'Começa com a tua primeira resposta.';

  @override
  String scoreMoveLabel(String name, String n) {
    return '$name: $n por esta resposta';
  }

  @override
  String scoreAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'de $n respostas',
      one: 'de 1 resposta',
      zero: 'de $n respostas',
    );
    return '$_temp0';
  }

  @override
  String get videoKicker => 'Vídeo';

  @override
  String get videoPlay => 'Reproduzir';

  @override
  String get videoPause => 'Pausar';

  @override
  String get videoWatchAgain => 'Ver de novo';

  @override
  String get videoOffline =>
      'O vídeo precisa de ligação. Toca para tentar de novo.';

  @override
  String get skillsRowTitle => 'O que queres aprender';

  @override
  String skillName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Pensamento crítico',
      'decisions': 'Decidir melhor',
      'money': 'Dinheiro e poupança',
      'numbers': 'Números e estatística',
      'talk': 'Comunicar',
      'persuade': 'Persuadir',
      'people': 'Compreender pessoas',
      'fakes': 'Detetar falsidades',
      'science': 'Pensar como cientista',
      'focus': 'Concentração',
      'lead': 'Liderança',
      'culture': 'Cultura geral',
      'other': '$key',
    });
    return '$_temp0';
  }

  @override
  String skillLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'Distinguir um bom argumento de um que engana.',
      'decisions': 'Escolher com riscos e probabilidades, não por instinto.',
      'money': 'Preços, juros, promoções: para onde vai o teu dinheiro.',
      'numbers': 'Ler percentagens e gráficos sem te deixares enganar.',
      'talk': 'Fazeres-te entender, a falar e a escrever.',
      'persuade': 'Convencer, e perceber quando te tentam convencer.',
      'people': 'Porque é que as pessoas fazem o que fazem.',
      'fakes': 'Reconhecer notícias falsas, fotos manipuladas e estudos inflacionados.',
      'science': 'Testar uma ideia antes de acreditar nela.',
      'focus': 'Manter a atenção onde importa, durante mais tempo.',
      'lead': 'Liderar um grupo e decidir por todos.',
      'culture': 'História, ciência, arte: o que todos citam.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get perkFiveShort => 'Ao teu nível, e as que falhas voltam.';

  @override
  String get perkShelvesTitle => 'Livros em 15 minutos, e todos os cursos';

  @override
  String get perkShelvesLine => 'Todos abertos. Os livros também se ouvem.';

  @override
  String get perkGapShort => 'Quão certo estás contra quanto acertas.';

  @override
  String get perkReadShort => 'Para reabrir quando quiseres.';

  @override
  String get trialToday => 'Hoje · todo o Astute+, grátis';

  @override
  String trialReminder(int day) {
    return 'Dia $day · avisamos-te';
  }

  @override
  String trialCharge(int day, String price, String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {
      'year': 'por ano',
      'other': 'por mês',
    });
    return 'Dia $day · $price $_temp0, com renovação automática até cancelares';
  }

  @override
  String chargedTodayRenews(String price, String suffix) {
    return '$price$suffix cobrados hoje, com renovação automática até cancelares';
  }

  @override
  String renewsAfterFree(int days, String price, String suffix) {
    return '$days dias grátis, depois $price$suffix, com renovação automática até cancelares';
  }

  @override
  String cancelHow(String where) {
    return 'Cancela quando quiseres em $where, pelo menos 24 horas antes da renovação.';
  }

  @override
  String get cancelWhereIos => 'Definições › o teu nome › Subscrições';

  @override
  String get cancelWhereAndroid =>
      'Google Play › Pagamentos e subscrições › Subscrições';

  @override
  String storeAsking(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'A pedir os preços à App Store…',
      'other': 'A pedir os preços ao Google Play…',
    });
    return '$_temp0';
  }

  @override
  String storeUnreachable(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Não foi possível contactar a App Store',
      'other': 'Não foi possível contactar o Google Play',
    });
    return '$_temp0';
  }

  @override
  String get storeUnreachableLine =>
      'Os preços e o período experimental vêm da loja. Verifica a ligação e tenta outra vez.';

  @override
  String get tryAgain => 'Tentar de novo';

  @override
  String get purchasePending =>
      'À espera de aprovação. O Astute+ abre assim que o pagamento for concluído.';

  @override
  String get oneMoment => 'Um momento…';

  @override
  String get purchaseConfirming => 'A confirmar o pagamento…';

  @override
  String get purchaseConfirmingSlow =>
      'Está a demorar mais do que o habitual. O pagamento está seguro: o Astute+ ativa-se sozinho.';

  @override
  String get closeLabel => 'Fechar';

  @override
  String get thatDidNotGoThrough => 'Isso não passou.';

  @override
  String get plusIsBack => 'O Astute+ está de volta.';

  @override
  String get nothingToRestore => 'Nada para restaurar nesta conta.';

  @override
  String get planYearly => 'Anual';

  @override
  String get planMonthly => 'Mensal';

  @override
  String get perYearShort => '/ano';

  @override
  String get perMonthShort => '/mês';

  @override
  String get perYear => 'por ano';

  @override
  String aMonth(String price) {
    return '$price por mês';
  }

  @override
  String savePercent(int n) {
    return 'POUPA $n%';
  }

  @override
  String get perMonth => 'por mês';

  @override
  String get billedMonthly => 'cobrado mensalmente';

  @override
  String get cancelTheTrial => 'Cancelar o teste';

  @override
  String get cancelAnyTime => 'Cancela quando quiseres';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get termsOfUse => 'Termos de uso';

  @override
  String get privacyPolicy => 'Privacidade';

  @override
  String planPrice(String label, String price, String per) {
    return '$label, $price $per';
  }

  @override
  String get pickASideNoRightAnswer =>
      'Escolhe um lado. Não há resposta certa.';

  @override
  String get estimateCloseEnough => 'Estima. Chegar perto conta.';

  @override
  String get tapToReveal => 'Toca para revelar';

  @override
  String get verdictRight => 'Certo.';

  @override
  String get verdictClose => 'Perto o suficiente.';

  @override
  String get verdictWrong => 'Não exatamente.';

  @override
  String verdictSure(int pct) {
    return 'Estavas $pct% seguro.';
  }

  @override
  String verdictYouSaid(String given) {
    return 'Disseste $given';
  }

  @override
  String verdictYouSaidSure(String given, int pct) {
    return 'Disseste $given, com $pct% de certeza';
  }

  @override
  String verdictRightIs(String answer) {
    return 'Certa: $answer';
  }

  @override
  String verdictRightWithin(String answer, String low, String high) {
    return 'Certa: $answer (contava de $low a $high)';
  }

  @override
  String get giveMeANudge => 'Dá-me uma pista';

  @override
  String get beingRightMattersLess =>
      'Acertar importa menos do que saber com que frequência acertas.';

  @override
  String get writeItBeforeTheirs => 'Escreve-o antes de leres o deles.';

  @override
  String get youAnsweredThisOne => 'A esta já respondeste.';

  @override
  String get reviewGotIt => 'Acertaste';

  @override
  String get reviewNotThisTime => 'Desta vez não';

  @override
  String get reviewSkipped => 'Saltaste esta';

  @override
  String get reviewYourSide => 'O teu lado';

  @override
  String get reviewYourAnswer => 'A tua resposta';

  @override
  String get reviewTapForWhy => 'Toca numa resposta para ver porquê.';

  @override
  String reviewYouSaid(String answer) {
    return 'A tua resposta: $answer';
  }

  @override
  String difficultyLabel(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'easy': 'Fácil',
      'medium': 'Média',
      'hard': 'Difícil',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String commitBeforeYouTurn(String difficulty) {
    return '$difficulty · compromete-te antes de o virares.';
  }

  @override
  String get yourAnswer => 'A tua resposta';

  @override
  String get checkMyAnswer => 'Verificar a minha resposta';

  @override
  String get howSureAreYou => 'Quão seguro estás?';

  @override
  String percentSure(int n) {
    return '$n por cento seguro';
  }

  @override
  String get inOneLineWhy => 'Numa linha — porquê?';

  @override
  String get because => 'Porque…';

  @override
  String get nowShowMeTheOtherSide => 'Agora mostra-me o outro lado';

  @override
  String get skipShowMeAnyway => 'Saltar — mostra na mesma';

  @override
  String get youTookCaps => 'ESCOLHESTE';

  @override
  String get putSimplyCaps => 'EM POUCAS PALAVRAS';

  @override
  String get explainLikeImThree => 'Explica-me como a uma criança';

  @override
  String get whatTheOtherSideSaysCaps => 'O QUE DIZ O OUTRO LADO';

  @override
  String get whatTheOtherSideSays => 'O que diz o outro lado';

  @override
  String theTrap(String trap) {
    return 'A armadilha: $trap';
  }

  @override
  String youTookTheSide(String side) {
    return 'Escolheste o lado: $side';
  }

  @override
  String atPercentSure(int n) {
    return ' com $n% de certeza';
  }

  @override
  String youGotThisOne(String sure) {
    return 'Acertaste esta$sure';
  }

  @override
  String youSaidAnswer(String answer, String sure) {
    return 'Disseste $answer$sure';
  }

  @override
  String get swipeForTheNextOne => 'Desliza para a próxima';

  @override
  String get musicSound => 'Som nas cartas de música';

  @override
  String get musicSoundIsOff => 'O som das cartas de música está desligado.';

  @override
  String get musicSoundTurnOn => 'Ligar';

  @override
  String get thatWasTheOnlyOne => 'Era a única';

  @override
  String get lastOne => 'A última';

  @override
  String deckEndTitle(String word) {
    return 'Já viste as $word.';
  }

  @override
  String get deckEndAgain => 'Recomeçar pela primeira';

  @override
  String indexOfN(int i, int n) {
    return '$i/$n';
  }

  @override
  String get couldNotRenderCard => 'Não foi possível desenhar a carta.';

  @override
  String get textCopiedInstead => 'Em vez disso, o texto foi copiado.';

  @override
  String get copiedToClipboard => 'Copiado para a área de transferência.';

  @override
  String get rendering => 'A desenhar…';

  @override
  String get theSourceGoesWithIt => 'A fonte vai com ele';

  @override
  String get shareMyDay => 'Partilhar';

  @override
  String climbedTo(String rung) {
    return 'Hoje subiste para $rung';
  }

  @override
  String rightOfAsked(int right, int asked) {
    return '$right de $asked certas';
  }

  @override
  String saidSure(int sure) {
    return '$sure% de certeza';
  }

  @override
  String cardsCameBack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n cartas a que respondeste há dias, de volta para ver se ficaram',
      one: 'Uma carta a que respondeste há dias, de volta para ver se ficou',
    );
    return '$_temp0';
  }

  @override
  String get cameBack => 'Ainda te lembras?';

  @override
  String get holdACardYouLike => 'Gostas? Mantém premida';

  @override
  String likedToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n gostadas hoje',
      one: '1 gostada hoje',
      zero: '$n gostadas hoje',
    );
    return '$_temp0';
  }

  @override
  String get liked => 'Gostei';

  @override
  String likedN(int n) {
    return 'Gostei · $n';
  }

  @override
  String get nothingLikedYet => 'Ainda nada de que gostaste';

  @override
  String get likeThisPill => 'Gosto desta carta';

  @override
  String get removeFromLiked => 'Tirar dos gostos';

  @override
  String get removedFromLiked => 'Tirada dos gostos.';

  @override
  String get lessLikeThis => 'Menos como esta';

  @override
  String get whatYouLikedLandsHere => 'As que voltarias a ler';

  @override
  String get holdToLikeLandsHere =>
      'Mantém premida uma carta de que gostes e ela aterra aqui — e a app dá-te mais assim.';

  @override
  String get tapTheBookmarkLandsHere =>
      'Toca no marcador de qualquer carta e ela aterra aqui — as que mudaram a tua forma de pensar, guardadas.';

  @override
  String get nudgeTitle => 'As tuas cinco estão prontas';

  @override
  String get nudgeEveningTitle => 'Ainda há tempo para as tuas cinco';

  @override
  String get nudgeBookTitle => 'Grátis esta semana';

  @override
  String nudgeBookBody(String title, String author, int minutes) {
    return '$title, de $author: as grandes ideias em $minutes minutos.';
  }

  @override
  String get nudgeFreezeTitle => 'A tua sequência está protegida';

  @override
  String nudgeFreezeBody(String question) {
    return 'Ontem ficou protegido. Hoje: $question';
  }

  @override
  String get nudgeSureTitle => 'Desta tinhas a certeza';

  @override
  String nudgeSureBody(String question, int sure) {
    return '$question — disseste $sure%.';
  }

  @override
  String nudgeTwoWeeksTitle(int read) {
    return 'Há duas semanas tinhas lido $read cartas';
  }

  @override
  String nudgeTwoWeeksBody(int gap, String question) {
    return 'A tua confiança estava $gap pontos ao lado. Hoje: $question';
  }

  @override
  String nudgeTwoWeeksBodyNoGap(int answered, String question) {
    return '$answered respondidas até agora. Hoje: $question';
  }

  @override
  String get yourJourney => 'A tua viagem';

  @override
  String journeySince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Desde a tua última visita, há $days dias',
      one: 'Desde a tua última visita, ontem',
      zero: 'Desde a tua última visita, hoje',
    );
    return '$_temp0';
  }

  @override
  String journeySinceMark(String n) {
    return '$n desde a tua última visita';
  }

  @override
  String get thePath => 'O caminho';

  @override
  String get youAreHere => 'ESTÁS AQUI';

  @override
  String reachedOn(String date) {
    return 'Alcançado a $date';
  }

  @override
  String readSoFar(int n, int of) {
    return '$n de $of lidas até agora';
  }

  @override
  String nRead(int n) {
    return '$n lidas';
  }

  @override
  String get topLevel => 'Nível máximo';

  @override
  String plusNToday(int n) {
    return '+$n hoje';
  }

  @override
  String get bySubject => 'Por tema';

  @override
  String get pts => 'pontos';

  @override
  String nStillWithYou(int n) {
    return '$n ainda contigo';
  }

  @override
  String nMoves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n truques',
      one: '1 truque',
      zero: '$n truques',
    );
    return '$_temp0';
  }

  @override
  String get scoreStartsToday => 'A tua pontuação começa com as cinco de hoje.';

  @override
  String get anonymousUsage => 'Dados de utilização';

  @override
  String get anonymousUsageLine =>
      'Como a app é usada — o que se lê, guarda e diz, e o que falha — para que as próximas cartas sejam melhores. Nunca o teu nome, o teu email ou o que escreves.';

  @override
  String get usageOn => 'Partilhados, sem o teu nome nem as tuas palavras.';

  @override
  String get usageOff => 'Já não se mede nada.';

  @override
  String get consentTitle => 'Ajudas a melhorar o Astute?';

  @override
  String get consentLine =>
      'Partilha como usas a app — nunca o teu nome, o teu email ou o que escreves.';

  @override
  String get consentCardLine =>
      'Contamos como a app é usada, sem publicidade e nunca com o teu nome.';

  @override
  String get consentNo => 'Não, obrigado';

  @override
  String get consentYes => 'Sim, partilhar';

  @override
  String consentChangeLater(String profile, String setting) {
    return 'Podes mudar isto quando quiseres em $profile, em $setting.';
  }

  @override
  String get genresTitle => 'Que partes?';

  @override
  String get genresLine =>
      'Toca num género para o saltar. Mantém premido e os temas mais pequenos lá dentro abrem-se logo abaixo.';

  @override
  String get partsOfferLine =>
      'Ao fim de uns dias, já conheces as cartas. Em cada tema, fica com as partes que queres e deixa o resto.';

  @override
  String get partsOfferRow => 'Escolhe as partes de cada tema de que gostas';

  @override
  String get partsOfferChoose => 'Escolher as partes';

  @override
  String get partsOfferNotNow => 'Agora não';

  @override
  String get insideGenre => 'Dentro';

  @override
  String nOfSixOn(int n, int total) {
    return '$n de $total ativos';
  }

  @override
  String get offInYourMix => 'fora da tua mistura';

  @override
  String continueGenresOn(int on, int total) {
    return 'Continuar · $on de $total géneros ativos';
  }

  @override
  String get mixRarely => 'Raramente';

  @override
  String get mixSometimes => 'Às vezes';

  @override
  String get mixOften => 'Muitas vezes';

  @override
  String get mixALot => 'Muito';

  @override
  String get mixFull => 'No máximo';

  @override
  String get forYouChip => 'PARA TI';

  @override
  String get againChip => 'DE NOVO';

  @override
  String get magicLine =>
      'Cinco cartas por dia escolhidas para ti: da tua mistura, ao teu nível, e as que falhas voltam. A partir de amanhã.';

  @override
  String get plusCardHeadline => 'As cinco, tuas.';

  @override
  String get plusCardLine =>
      'Cinco cartas por dia da tua mistura, ao teu nível. A tua viagem. Todo o teu arquivo.';

  @override
  String get archiveBeforeThisWeek => 'Antes desta semana';

  @override
  String get weekKeptThreeOwn =>
      'Sete dias seguidos: amanhã três das cinco são tuas.';

  @override
  String get weekKeptSundayFourOwn =>
      'Sete dias seguidos, e amanhã é domingo: quatro das cinco são tuas.';

  @override
  String get topOfTheWeek => 'Top da semana';

  @override
  String get topOfTheMonth => 'Top do mês';

  @override
  String topIn(String subject) {
    return 'Top em $subject';
  }

  @override
  String get topLineWeek =>
      'As mais gostadas, guardadas e contadas nos últimos 7 dias';

  @override
  String get topLineMonth =>
      'As mais gostadas, guardadas e contadas nos últimos 30 dias';

  @override
  String get topWeek => 'Semana';

  @override
  String get topMonth => 'Mês';

  @override
  String topReaders(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n leitores',
      one: '1 leitor',
      zero: '$n leitores',
    );
    return '$_temp0';
  }

  @override
  String get topPicksTitle => 'Escolhas da Astute';

  @override
  String get topPicksLine => 'Boas cartas para começar.';

  @override
  String get readMark => 'Lida';

  @override
  String get lovedSinceTheStart => 'As mais amadas desde o início';

  @override
  String lovedIn(String subject) {
    return 'As mais amadas em $subject';
  }

  @override
  String get lovedLine =>
      'O que os leitores mais guardaram e tu ainda não leste';

  @override
  String get forYouShelf => 'Para ti';

  @override
  String get forYouLine => 'O que a tua leitura põe em primeiro';

  @override
  String get cardComing => 'A carregar';

  @override
  String get cardNoSignal => 'Sem ligação';

  @override
  String get cardNoSignalLine => 'Aparece assim que voltares a ter ligação.';

  @override
  String get exploreOffline =>
      'Estás sem ligação. Este é o Explorar tal como foi lido da última vez.';

  @override
  String get askYourselfCaps => 'PERGUNTA-TE';

  @override
  String get themeMyths => 'Mitos desfeitos';

  @override
  String get themeMythsLine =>
      'O que quase todos acreditam, e porque está errado';

  @override
  String get themeParadoxes => 'Paradoxos';

  @override
  String get themeParadoxesLine =>
      'Duas coisas verdadeiras que não deviam sê-lo juntas';

  @override
  String get themeNumbers => 'Números que surpreendem';

  @override
  String get themeNumbersLine => 'Onde o número é a reviravolta';

  @override
  String get themePractical => 'Para usar hoje';

  @override
  String get themePracticalLine =>
      'Algo para experimentar, ou para lançar numa conversa, antes da noite';

  @override
  String get themeOrigins => 'De onde vem';

  @override
  String get themeOriginsLine => 'A origem de coisas que usas todos os dias';

  @override
  String get themeStories => 'Histórias verdadeiras';

  @override
  String get themeStoriesLine => 'Coisas que aconteceram mesmo';

  @override
  String get storyHint => 'Toca para continuar · mantém premido para pausar';

  @override
  String get storyTapOn => 'Toca para continuar';

  @override
  String get storyPrevious => 'Anterior';

  @override
  String get storyClose => 'Fechar a história';

  @override
  String get storySave => 'Guardar';

  @override
  String get storySaved => 'Guardada';

  @override
  String get storyShare => 'Partilhar';

  @override
  String get storyOpenCard => 'Abrir a carta';

  @override
  String get themeDebates => 'Escolhe um lado';

  @override
  String get themeDebatesLine =>
      'Não há resposta certa, só um argumento melhor';

  @override
  String get themeWorkItOut => 'Faz as contas';

  @override
  String get themeWorkItOutLine =>
      'Adivinha o número antes de a carta to dizer';

  @override
  String get themeSeen => 'Para ver';

  @override
  String get themeSeenLine => 'Cartas que desenham a sua ideia';

  @override
  String get themeSharpest => 'Para os mais afiados';

  @override
  String get themeSharpestLine => 'As cartas mais difíceis que há';

  @override
  String get themePast0 => 'O mundo antigo';

  @override
  String get themePast1 => 'Dos séculos XVII ao XIX';

  @override
  String get themePast2 => 'O século passado';

  @override
  String get themePastLine => 'Uma época diferente de cada vez';

  @override
  String get themePlace0 => 'Ásia e Médio Oriente';

  @override
  String get themePlace1 => 'As Américas';

  @override
  String get themePlace2 => 'Europa';

  @override
  String get themePlaceLine => 'Uma parte do mundo diferente de cada vez';

  @override
  String get themeTrueOrFalse => 'Verdadeiro ou falso?';

  @override
  String get themeTrueOrFalseLine => 'Decide antes de virar. Quase todos erram';

  @override
  String get themeReasoning => 'Só raciocínio';

  @override
  String get themeReasoningLine =>
      'Nada para decorar: só uma forma de pensar nisso';

  @override
  String get themeIdeas => 'Grandes ideias';

  @override
  String get themeIdeasLine =>
      'A teoria por trás das coisas, uma ideia de cada vez';

  @override
  String get themeCurious => 'Só curiosidade';

  @override
  String get themeCuriousLine => 'Pelo gosto de saber porquê';

  @override
  String get themeMoving => 'Em movimento';

  @override
  String get themeMovingLine => 'O que está a mudar agora, e porque importa';

  @override
  String get themeHowItWorks => 'Como funciona mesmo';

  @override
  String get themeHowItWorksLine =>
      'O mecanismo por trás de algo que vês todos os dias';

  @override
  String get themePuzzles => 'Enigmas';

  @override
  String get themePuzzlesLine => 'Quebra-cabeças para uma caneta e um minuto';

  @override
  String weekRecapMore(int n) {
    return 'Mais $n da tua semana com Astute+';
  }

  @override
  String get weekReviewTitle => 'Revê a semana';

  @override
  String get weekReviewLine =>
      'As perguntas das tuas cartas desta semana. Responde outra vez: é assim que ficam.';

  @override
  String get weekReviewGo => 'Rever';

  @override
  String get weekReviewNone =>
      'As cartas que leres esta semana voltam aqui, para rever.';

  @override
  String get plusInTheApp =>
      'O Astute+ está na app: descarrega o Astute no iPhone ou Android para começar o teste gratuito.';

  @override
  String get purchaseComplete => 'Compra concluída.';

  @override
  String get trialStartedTitle => 'Período experimental iniciado.';

  @override
  String get successWelcome =>
      'Boas-vindas ao Astute+. As cinco cartas de hoje estão prontas.';

  @override
  String successWelcomeNamed(String name) {
    return 'Boas-vindas ao Astute+, $name. As cinco cartas de hoje estão prontas.';
  }

  @override
  String get successWelcomeTomorrow =>
      'Boas-vindas ao Astute+. As cinco de amanhã são todas tuas.';

  @override
  String successWelcomeTomorrowNamed(String name) {
    return 'Boas-vindas ao Astute+, $name. As cinco de amanhã são todas tuas.';
  }

  @override
  String get successFiveCards => '5 cartas por dia';

  @override
  String get successArchive => 'Arquivo completo';

  @override
  String successPlanName(String plan) {
    return 'Astute+ $plan';
  }

  @override
  String successFreeUntil(String date, String price, String suffix) {
    return 'Grátis até $date, depois $price$suffix';
  }

  @override
  String successRenewsLine(String date, String price, String suffix) {
    return 'Renova em $date · $price$suffix';
  }

  @override
  String get successReceipt => 'Recibo';

  @override
  String get letsStart => 'Vamos começar';

  @override
  String successFootFirstCharge(String date) {
    return 'Primeira cobrança em $date · cancela quando quiseres';
  }

  @override
  String successFootRenews(String date) {
    return 'Renova em $date · cancela quando quiseres';
  }

  @override
  String get tryToday => 'EXPERIMENTA HOJE';

  @override
  String minutesShort(int n) {
    return '$n MIN';
  }

  @override
  String get sideOr => 'ou';

  @override
  String get nextStep => 'Passo seguinte';

  @override
  String get showAllSteps => 'Ver tudo';

  @override
  String get revealSeePicture => 'Ver o desenho';

  @override
  String get revealPlayScene => 'Experimenta tu';

  @override
  String get revealBackToAnswer => 'Voltar à resposta';

  @override
  String get revealShowWorking => 'Ver o raciocínio';

  @override
  String get sceneLockIn => 'Confirmar';

  @override
  String get placeItDrag => 'Arrasta ao longo da régua.';

  @override
  String get placeItHappy => 'Fica assim?';

  @override
  String get placeItEstimate => 'O teu palpite';

  @override
  String get placeItNotSet => 'ainda por definir';

  @override
  String get placeItLock => 'Confirmar o meu palpite';

  @override
  String get sceneYou => 'TU';

  @override
  String get sceneTruth => 'REAL';

  @override
  String get sceneTryAgain => 'De novo';

  @override
  String get sceneDrawHint => 'Desenha o teu palpite com o dedo';

  @override
  String get sceneHoldHint => 'Pressiona e segura';

  @override
  String get sceneSwipeHint => 'Desliza ou toca';

  @override
  String get sceneCluesHint => 'Escolhe já ou vira a próxima pista';

  @override
  String get sceneNextClue => 'Próxima pista';

  @override
  String get sceneTranslateHint => 'Toca numa frase marcada';

  @override
  String get sceneTrickHint => 'Toca na parte que engana';

  @override
  String get sceneWhyHint => 'Continua a tocar, até à raiz';

  @override
  String get sceneTapToPick => 'Toca na tua escolha';

  @override
  String get sceneShowMe => 'Mostra-me';

  @override
  String get sceneYourGuess => 'O teu palpite';

  @override
  String sceneNOfM(int n, int m) {
    return '$n de $m';
  }

  @override
  String get reportProblem => 'Reportar um problema';

  @override
  String get reportedThanks => 'Reportado. Obrigado.';

  @override
  String get reportTitle => 'O que está errado nesta carta?';

  @override
  String get reportLead =>
      'Verificamos cada aviso nas fontes e corrigimos a carta.';

  @override
  String get reportFact => 'Um facto está errado';

  @override
  String get reportAnswer => 'A resposta dada como certa está errada';

  @override
  String get reportSource => 'A fonte não o confirma';

  @override
  String get reportUnclear => 'É confuso';

  @override
  String get reportTypo => 'Uma gralha ou uma linha partida';

  @override
  String get reportOther => 'Outra coisa';

  @override
  String get reportNoteHint => 'Algo que nos ajude a verificar (opcional)';

  @override
  String get reportSend => 'Enviar';

  @override
  String get reportSentToast => 'Obrigado. Vamos verificar.';

  @override
  String get journeyPointsOff => 'pontos ao lado';

  @override
  String journeyOffNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais $n respostas com a tua certeza, e fica medido.',
      one: 'Mais uma resposta com a tua certeza, e fica medido.',
    );
    return '$_temp0';
  }

  @override
  String get journeyYourScore => 'A tua pontuação';

  @override
  String journeyPointsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'pontos',
      one: 'ponto',
      zero: 'pontos',
    );
    return '$_temp0';
  }

  @override
  String journeyGainedIn(String n) {
    return '+$n em 4 semanas';
  }

  @override
  String journeyWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Esta semana, até agora, ganhaste $n pontos.',
      one: 'Esta semana, até agora, ganhaste $n ponto.',
      zero: 'Esta semana, até agora, ganhaste $n pontos.',
    );
    return '$_temp0';
  }

  @override
  String journeyWeekOf(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Na semana de $date, ganhaste $n pontos.',
      one: 'Na semana de $date, ganhaste $n ponto.',
      zero: 'Na semana de $date, ganhaste $n pontos.',
    );
    return '$_temp0';
  }

  @override
  String journeyCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas',
      one: '$n carta',
      zero: '$n cartas',
    );
    return '$_temp0';
  }

  @override
  String journeyScoreCaption(String date) {
    return 'A tua pontuação no fim de cada semana desde $date. Toca num ponto para veres essa semana.';
  }

  @override
  String journeyLevelOf(int n, int of) {
    return 'Nível $n de $of';
  }

  @override
  String journeyStepFrom(String what, String rung) {
    return '$what\npara $rung';
  }

  @override
  String journeyToGoCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas',
      one: '1 carta',
      zero: '$n cartas',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n respostas',
      one: '1 resposta',
      zero: '$n respostas',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n respostas com a tua certeza',
      one: '1 resposta com a tua certeza',
      zero: '$n respostas com a tua certeza',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas retidas',
      one: '1 carta retida',
      zero: '$n cartas retidas',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pontos',
      one: '1 ponto',
      zero: '$n pontos',
    );
    return '$_temp0';
  }

  @override
  String get journeyWorth => 'Quanto vale';

  @override
  String journeyBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n livros',
      one: '1 livro',
      zero: '$n livros',
    );
    return '$_temp0';
  }

  @override
  String journeyOrDocumentaries(int h) {
    return 'ou $h h de documentários';
  }

  @override
  String journeyToFirstBook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'faltam $n para o primeiro livro',
      one: 'falta 1 para o primeiro livro',
      zero: 'faltam $n para o primeiro livro',
    );
    return '$_temp0';
  }

  @override
  String get journeyInARow => 'Seguidos';

  @override
  String journeyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias',
      one: '$n dia',
      zero: '$n dias',
    );
    return '$_temp0';
  }

  @override
  String journeyBestActive(int best, int active, int days) {
    return 'Recorde $best · $active de $days';
  }

  @override
  String journeySubjectsOf(int n, int of) {
    return '$n de $of';
  }

  @override
  String journeySubjectsDashed(String month) {
    return 'temas · tracejado: $month';
  }

  @override
  String get journeySubjects => 'temas';

  @override
  String get journeyHowHard => 'Dificuldade';

  @override
  String get journeyOfThree => 'de 3';

  @override
  String get journeyHardNow => 'As cartas que abres.';

  @override
  String journeyHardThen(String v, String month) {
    return 'As cartas que abres. $v em $month';
  }

  @override
  String get journeyReadingTime => 'Tempo de leitura';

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
    return '$now min por semana, no início $was min';
  }

  @override
  String journeyMinThisWeek(int m) {
    return '$m min esta semana';
  }

  @override
  String journeyPointsOffFrom(int was) {
    return 'pontos ao lado, antes $was';
  }

  @override
  String journeyRungOrLess(String rung, int n) {
    return '$rung · máx. $n';
  }

  @override
  String get journeyRightWhenSure => 'Certo quando seguro';

  @override
  String journeyFromIn(String v, String month) {
    return 'Era $v em $month';
  }

  @override
  String get journeyMovesTitle => 'Truques que apanhas';

  @override
  String get journeySureEmpty => 'Aparece quando responderes com 80% ou mais.';

  @override
  String get journeyMovesEmpty =>
      'Aparece quando apanhares um truque em duas cartas.';

  @override
  String get journeyMissedEmpty =>
      'Seis respostas numa segunda área e fica medida.';

  @override
  String get journeyFillsAsYouRead => 'Vai-se preenchendo à medida que lês.';

  @override
  String journeyOfN(int n) {
    return 'de $n';
  }

  @override
  String journeyNewest(String name) {
    return 'Último: $name';
  }

  @override
  String journeyStillWithYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'cartas ainda contigo',
      one: 'carta ainda contigo',
      zero: 'cartas ainda contigo',
    );
    return '$_temp0';
  }

  @override
  String journeyRecallDays(int right, int of, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: 'um dia',
    );
    return '$right de $of após $_temp0';
  }

  @override
  String journeyRecallWeeks(int right, int of, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas',
      one: 'uma semana',
    );
    return '$right de $of após $_temp0';
  }

  @override
  String journeyActiveDays(int active, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      one: '1 dia',
      zero: '$days dias',
    );
    return '$active de $_temp0';
  }

  @override
  String get journeyMostlyMorning => 'Sobretudo de manhã';

  @override
  String get journeyMostlyAfternoon => 'Sobretudo à tarde';

  @override
  String get journeyMostlyEvening => 'Sobretudo à noite';

  @override
  String get journeyMostlyNight => 'Sobretudo de madrugada';

  @override
  String get journeyInTime => 'No tempo';

  @override
  String journeyYears(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString anos';
  }

  @override
  String journeyFromEra(String era) {
    return 'desde $era até hoje';
  }

  @override
  String get journeyEraAncient => 'a Antiguidade';

  @override
  String get journeyEraMedieval => 'a Idade Média';

  @override
  String get journeyEraEarlyModern => 'o século XVI';

  @override
  String get journeyEraNineteenth => 'o século XIX';

  @override
  String get journeyEraTwentieth => 'o século XX';

  @override
  String get journeyEraRecent => '2000';

  @override
  String get journeyInPlace => 'No mundo';

  @override
  String journeyRegions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n regiões',
      one: '1 região',
      zero: '$n regiões',
    );
    return '$_temp0';
  }

  @override
  String journeyPlacesAndSpace(String list) {
    return '$list e o espaço';
  }

  @override
  String get journeyRegionAmericas => 'Américas';

  @override
  String get journeyRegionEurope => 'Europa';

  @override
  String get journeyRegionAsia => 'Ásia';

  @override
  String get journeyRegionOceania => 'Oceânia';

  @override
  String get journeyRegionAfrica => 'África';

  @override
  String get journeyRegionMiddleEast => 'Médio Oriente';

  @override
  String get journeyTopics => 'Subtemas';

  @override
  String journeyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n descobertos',
      one: '1 descoberto',
      zero: '$n descobertos',
    );
    return '$_temp0';
  }

  @override
  String journeyTopicsMost(int n, String subject) {
    return '$n deles em $subject';
  }

  @override
  String get journeyWords => 'Palavras';

  @override
  String journeyNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n novas',
      one: '1 nova',
      zero: '$n novas',
    );
    return '$_temp0';
  }

  @override
  String get anotherOne => 'Outra';

  @override
  String answerIs(String said) {
    return 'Resposta: $said';
  }

  @override
  String get answeredAlready => 'Já respondida';

  @override
  String get anyCard => 'Qualquer tema, qualquer estante, uma carta';

  @override
  String betN(int n) {
    return 'Apostar $n';
  }

  @override
  String get betWord => 'Apostar';

  @override
  String get biggerLabel => 'Maior';

  @override
  String get biggerYouGotIt => 'Maior · acertaste';

  @override
  String cameBackAfterDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Passados $n dias',
      one: 'Passado um dia',
    );
    return '$_temp0';
  }

  @override
  String get cameBackAfterWeek => 'Passada uma semana';

  @override
  String cameBackAfterWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Passadas $n semanas',
      one: 'Passada uma semana',
    );
    return '$_temp0';
  }

  @override
  String get check => 'Verificar';

  @override
  String closerDone(String said, int right, int steps) {
    return 'É $said. Acertaste $right de $steps.';
  }

  @override
  String closerNoLess(String v) {
    return 'Não: é menos de $v.';
  }

  @override
  String closerNoMore(String v) {
    return 'Não: é mais de $v.';
  }

  @override
  String get closerStart => 'Três passos para lá chegar.';

  @override
  String closerYesLess(String v) {
    return 'Certo: é menos de $v.';
  }

  @override
  String closerYesMore(String v) {
    return 'Certo: é mais de $v.';
  }

  @override
  String get didYouKnow => 'Sabias?';

  @override
  String get didYouKnowLine => 'Vira-a e depois: novo para ti, ou já sabias?';

  @override
  String get dragToSet => 'Arrasta para escolher';

  @override
  String get dykAgain => 'Outra vez';

  @override
  String dykKnew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Sabias $n',
      one: 'Sabias 1',
      zero: 'Não sabias nenhuma',
    );
    return '$_temp0';
  }

  @override
  String dykNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n novas para ti',
      one: '1 nova para ti',
      zero: 'Nada de novo hoje',
    );
    return '$_temp0';
  }

  @override
  String get eraShortAncient => 'Antiguidade';

  @override
  String get eraShortEarlyModern => '1500–1800';

  @override
  String get eraShortMedieval => 'Idade Média';

  @override
  String get eraShortNineteenth => 'Século XIX';

  @override
  String get eraShortRecent => 'Século XXI';

  @override
  String get eraShortTwentieth => 'Século XX';

  @override
  String get fewCards => 'Em poucas cartas';

  @override
  String get fewCardsLine => 'Quando uma carta não chega para o explicar';

  @override
  String get firstLabel => 'Desde';

  @override
  String get forYouNow => 'Para ti, agora';

  @override
  String get hardBadge => 'Difícil';

  @override
  String hidesIn(String where) {
    return 'Tema: $where';
  }

  @override
  String get howSure => 'Até que ponto tenho a certeza, e porquê?';

  @override
  String inRange(int pts, String said) {
    return 'Dentro: +$pts pontos. É $said.';
  }

  @override
  String inYourMoves(int n) {
    return 'Nas tuas jogadas · $n×';
  }

  @override
  String itIs(String said) {
    return 'É $said.';
  }

  @override
  String get knewIt => 'Já sabia';

  @override
  String get less => 'Menos';

  @override
  String get lookFirst => 'Olha para o gráfico antes de acreditares no título.';

  @override
  String minutesLabel(int n) {
    return '$n min';
  }

  @override
  String missedRange(String said) {
    return 'Falhaste: é $said.';
  }

  @override
  String get modeBigger => 'Qual é maior?';

  @override
  String get modeCloser => 'Cada vez mais perto';

  @override
  String get modePick => 'Escolhe uma';

  @override
  String get modeRange => 'Aposta num intervalo';

  @override
  String get modeSlide => 'Desliza';

  @override
  String get modeStake => 'Faz a tua aposta';

  @override
  String get monthShelfLine => 'Um tema novo todos os meses, igual para todos';

  @override
  String moodMeta(int cards, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards cartas',
      one: '1 carta',
      zero: '$cards cartas',
    );
    return '$_temp0 · $minutes min';
  }

  @override
  String get moodTime => 'O tempo que tens';

  @override
  String get moodTitle => 'O teu humor, os teus minutos';

  @override
  String get moodTone => 'Tom';

  @override
  String get more => 'Mais';

  @override
  String moreOrLess(String v) {
    return 'Mais ou menos de $v?';
  }

  @override
  String get moveComparedToWhat => 'Muito ou pouco?';

  @override
  String get moveComparedToWhatLine =>
      '«Mais 30%» não quer dizer nada enquanto não souberes: comparado com quê?';

  @override
  String get askingTitle => 'Uma pergunta de cada tema';

  @override
  String askingIn(String subject) {
    return 'Perguntas de $subject';
  }

  @override
  String get askingLine =>
      'Iguais para todos. Primeiro responde, depois vê porquê';

  @override
  String get moveSampling => 'Quem falta nos dados?';

  @override
  String get moveSamplingLine =>
      'Qualquer estatística conta umas pessoas e deixa outras de fora. Quem falta pode virar a resposta ao contrário';

  @override
  String nOfM(int at, int of) {
    return '$at de $of';
  }

  @override
  String get newMove => 'Nova para ti';

  @override
  String get newToMe => 'Novo para mim';

  @override
  String get notEnoughPoints => 'Pontos insuficientes';

  @override
  String get notSureLine => 'Uma carta de qualquer parte da Astute';

  @override
  String get notSureTitle => 'Não sabes por onde começar?';

  @override
  String get openWord => 'Abrir';

  @override
  String get pickOneFirst => 'Escolhe uma primeiro';

  @override
  String rangeWidth(int w, int pts) {
    return '±$w · $pts pts';
  }

  @override
  String get rightLastTime => 'Certa da última vez';

  @override
  String get sayFalse => 'Falso';

  @override
  String get sayTrue => 'Verdadeiro';

  @override
  String get seriesAnchors => 'Primeiras impressões';

  @override
  String get seriesGrowth => 'Números que fogem ao controlo';

  @override
  String seriesMeta(int n, int m) {
    return '$n cartas · cerca de $m min';
  }

  @override
  String get seriesOdds => 'Probabilidades que enganam';

  @override
  String get seriesRetold => 'A história, recontada';

  @override
  String seriesStrand(String name) {
    return '$name, em poucas cartas';
  }

  @override
  String get seriesStudies => 'Porque é que os estudos enganam';

  @override
  String showAllN(int n) {
    return 'Mostrar as $n';
  }

  @override
  String get showFewer => 'Mostrar menos';

  @override
  String get sixtyAgain => 'Jogar outra vez';

  @override
  String sixtyIn(int s) {
    return 'em $s segundos';
  }

  @override
  String get sixtyLine => 'Oito verdadeiro ou falso. Segue o instinto';

  @override
  String get sixtyPerfect => 'As oito certas.';

  @override
  String sixtyScore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n certas até agora',
      one: '1 certa até agora',
      zero: 'Nenhuma certa ainda',
    );
    return '$_temp0';
  }

  @override
  String get sixtySecondsFor => 'segundos para oito\nverdadeiro ou falso';

  @override
  String sixtySecondsLeft(int s) {
    return '$s s';
  }

  @override
  String get sixtyStart => 'Começar';

  @override
  String get sixtyTimeUp => 'antes de o tempo acabar';

  @override
  String get sixtyTitle => 'Sessenta segundos';

  @override
  String slideOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Falhaste por $n pontos.',
      one: 'Falhaste por 1 ponto.',
      zero: 'Certeiro.',
    );
    return '$_temp0';
  }

  @override
  String get stakeLabel => 'Aposta';

  @override
  String stepOf(int at, int of) {
    return 'Passo $at de $of';
  }

  @override
  String get surpriseMe => 'Surpreende-me';

  @override
  String get tapIfBigger => 'Toca se for maior';

  @override
  String get tapToTurn => 'Toca para virar';

  @override
  String get tfRight => 'Certo. Abre-a para saberes porquê.';

  @override
  String tfWrong(String side) {
    return 'É $side. Abre-a para saberes porquê.';
  }

  @override
  String theAnswer(String said) {
    return 'A resposta: $said.';
  }

  @override
  String leanHint(String or) {
    return 'Desliza o «$or» até onde estás';
  }

  @override
  String leanHow(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '1': 'um pouco',
      '2': 'no geral',
      '3': 'com firmeza',
      'other': 'totalmente',
    });
    return '$_temp0';
  }

  @override
  String leanSays(String side, String how) {
    return '$side, $how';
  }

  @override
  String leanTook(String side) {
    return 'Escolheste $side';
  }

  @override
  String leanVerdict(String says) {
    return '$says. Abre-a para veres o outro lado.';
  }

  @override
  String get spotTitle => 'Descobre a falsa';

  @override
  String get spotLine =>
      'Quatro afirmações. Três são verdadeiras, uma é falsa.';

  @override
  String get spotPrompt => 'Toca na que achas que é falsa';

  @override
  String get spotConfirm => 'É esta a falsa';

  @override
  String get spotFound => 'Encontraste-a. As outras três são verdadeiras.';

  @override
  String get spotMissed => 'Essa não: é verdadeira. A falsa está riscada.';

  @override
  String get spotWhy => 'Toca em qualquer uma para leres porquê';

  @override
  String get spotYours => 'A tua escolha';

  @override
  String get todayLabel => 'Hoje';

  @override
  String get toneCurious => 'Curioso';

  @override
  String get toneLight => 'Leve';

  @override
  String get toneSerious => 'Sério';

  @override
  String get toneTough => 'Puxado';

  @override
  String get unmaskBack => 'Mostrar como foi publicado';

  @override
  String get unmaskFlipped => 'Virar para o lado certo';

  @override
  String get unmaskLine => 'Mesmos números, outra imagem';

  @override
  String get unmaskStretched => 'Usar uma escala justa';

  @override
  String get unmaskTitle => 'Desmascara o gráfico';

  @override
  String get unmaskTotals => 'Tornar a comparação justa';

  @override
  String get unmaskTruncated => 'Começar o eixo no zero';

  @override
  String get unmaskWindow => 'Mostrar a série toda';

  @override
  String get unmaskMisleadTitle => 'Gráficos que enganam';

  @override
  String get unmaskMisleadLine =>
      'Os números são verdadeiros. O truque está no desenho.';

  @override
  String get unmaskAsk => 'Este gráfico engana. Consegues ver como?';

  @override
  String get unmaskShowTrick => 'Mostrar o truque';

  @override
  String get unmaskHideTrick => 'Esconder o truque';

  @override
  String get unmaskOriginal => 'Original';

  @override
  String get unmaskCorrected => 'Corrigido';

  @override
  String unmaskTrickTruncated(String from) {
    return 'O eixo começa em $from, não em zero.';
  }

  @override
  String unmaskTrickZoomed(String low, String high) {
    return 'O eixo só vai de $low a $high, por isso uma pequena mudança parece enorme.';
  }

  @override
  String unmaskTrickWide(String low, String high) {
    return 'O eixo vai de $low a $high, por isso uma mudança real parece plana.';
  }

  @override
  String unmaskTrickWindow(String shown, String all) {
    return 'Mostra só $shown, mas os dados cobrem $all.';
  }

  @override
  String get unmaskTrickTotals =>
      'Compara totais brutos, não uma medida justa.';

  @override
  String get unmaskTrickFlippedRise =>
      'O eixo está de pernas para o ar: uma subida parece uma descida.';

  @override
  String get unmaskTrickFlippedFall =>
      'O eixo está de pernas para o ar: uma descida parece uma subida.';

  @override
  String get whatIfTrue => 'E se for verdade?';

  @override
  String get whatIfTrueLine =>
      'Cartas que continuam a trabalhar depois de as fechares';

  @override
  String get whatYouBelieve => 'Aquilo em que acreditas';

  @override
  String get wrongLastTime => 'Errada da última vez';

  @override
  String youLose(int n) {
    return 'Perdes $n.';
  }

  @override
  String youWin(int n) {
    return 'Ganhas $n.';
  }

  @override
  String get yourPick => 'A tua escolha';

  @override
  String placeNearYou(String place) {
    return 'Perto de ti · $place';
  }

  @override
  String placeYourRegion(String place) {
    return 'A tua região · $place';
  }

  @override
  String placeYourCountry(String place) {
    return 'O teu país · $place';
  }

  @override
  String get sundayOneMore => 'Domingo: mais uma escolhida para ti';

  @override
  String get whereYouLive => 'Onde vives';

  @override
  String get whereYouLiveLine =>
      'Primeiro a tua cidade, depois a região, depois o país';

  @override
  String get whereYouLiveAsk =>
      'Cartas sobre a tua cidade, a tua região e o teu país: no máximo uma por dia, e esta estante. Só se guarda a cidade, nunca onde estás exatamente.';

  @override
  String get whereYouLiveSwitchOn => 'Ativar';

  @override
  String get gateUpdateTitle => 'Atualiza o Astute';

  @override
  String gateUpdateLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'A nova está à tua espera na App Store',
      'google': 'A nova está à tua espera no Google Play',
      'other': 'A nova está à tua espera na tua loja de aplicações',
    });
    return 'Esta versão já não pode continuar. $_temp0, com as tuas cartas e a tua sequência tal como as deixaste.';
  }

  @override
  String get gateUpdateButton => 'Atualizar';

  @override
  String get gateSoftTitle => 'Há uma nova versão do Astute';

  @override
  String gateSoftLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'Está à tua espera na App Store.',
      'google': 'Está à tua espera no Google Play.',
      'other': 'Está à tua espera na tua loja de aplicações.',
    });
    return '$_temp0 Atualizar demora um instante, e as tuas cartas e a tua sequência ficam como estão.';
  }

  @override
  String get gateSoftLater => 'Mais tarde';

  @override
  String get gatePauseTitle => 'O Astute está a fazer uma pequena pausa';

  @override
  String get gatePauseLine =>
      'Estamos a corrigir uma coisa nos bastidores. Tudo o que fizeste está seguro. Tenta outra vez daqui a pouco.';

  @override
  String get gatePauseTrying => 'A tentar outra vez…';

  @override
  String get gatePauseStill =>
      'Ainda em pausa. Tenta outra vez daqui a uns minutos.';

  @override
  String purposeReadOrDoCount(int toDo, int toRead) {
    return '$toDo para fazer, $toRead para ler';
  }

  @override
  String purposeShelfCount(int toDo, int toRead) {
    return '$toDo para fazer · $toRead para ler';
  }

  @override
  String get purposeFilterToRead => 'Ler';

  @override
  String get purposeFilterToDo => 'Fazer';

  @override
  String purposeVerb(String verb) {
    String _temp0 = intl.Intl.selectLogic(verb, {
      'trueFalse': 'Verdadeiro ou falso',
      'pick': 'Escolhe uma',
      'typeNumber': 'Escreve um número',
      'bet': 'Aposta no número',
      'side': 'Escolhe um lado',
      'youFirst': 'Tu primeiro',
      'moveIt': 'Mexe e vê',
      'whatNext': 'O que acontece a seguir?',
      'spotTrick': 'Descobre o truque',
      'drawIt': 'Desenha',
      'sortThem': 'Separa-os',
      'putInOrder': 'Põe por ordem',
      'holdIt': 'Mantém premido',
      'growSample': 'Aumenta a amostra',
      'askWhy': 'Pergunta porquê',
      'sayPlainly': 'Di-lo de forma simples',
      'pairUp': 'Emparelha',
      'followClues': 'Segue as pistas',
      'look': 'Só olhar',
      'listen': 'Ouve',
      'other': '$verb',
    });
    return '$_temp0';
  }

  @override
  String purposeVerbRead(int n) {
    return 'Ler · $n min';
  }

  @override
  String get purposeCommitNote =>
      'Responde aqui e depois abre a carta para veres se acertaste. Um palpite com que te comprometes fica contigo mais tempo.';

  @override
  String get purposeCommitTitle => 'Primeiro responde';

  @override
  String get purposeCommitLine => 'Diz o que pensas e depois abre a carta';

  @override
  String get purposeInYourHeadLine => 'Um número a que chegar de cabeça';

  @override
  String get purposeInYourHead => 'De cabeça';

  @override
  String get purposeMoveKicker => 'Uma jogada';

  @override
  String purposeMoveNew(int points) {
    return 'Nova · +$points quando a dominares';
  }

  @override
  String purposeMoveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Taxas de base',
      'survivorship': 'Sobrevivência',
      'regression': 'Regressão à média',
      'confirmation': 'Confirmação',
      'anchoring': 'Ancoragem',
      'sampling': 'Amostragem',
      'confounding': 'Fator de confusão',
      'counterfactual': 'Comparado com quê',
      'multipleComparisons': 'Muitas tentativas',
      'availability': 'Disponibilidade',
      'sunkCost': 'Custo afundado',
      'conjunction': 'Conjunção',
      'conditional': 'Probabilidade condicionada',
      'independence': 'Independência',
      'coincidence': 'Coincidência',
      'exponential': 'Crescimento exponencial',
      'reflection': 'A resposta rápida',
      'simpson': 'Totais',
      'estimation': 'Estimativa',
      'computation': 'Fazer as contas',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'A precisão de um teste não é a probabilidade de seres tu',
      'survivorship': 'Os dados que tens são os que sobreviveram',
      'regression': 'Os extremos voltam sozinhos à média',
      'confirmation': 'Procurar um sim não é um teste',
      'anchoring': 'O primeiro número dito mexe em todos os seguintes',
      'sampling': 'Quem foi parar à amostra decide o que ela pode dizer',
      'confounding': 'Talvez outra coisa cause as duas',
      'counterfactual': 'Uma mudança não diz nada sem um grupo de controlo',
      'multipleComparisons': 'Testa coisas suficientes e uma passa',
      'availability': 'Fácil de imaginar não é o mesmo que frequente',
      'sunkCost': 'O que se gastou está gasto; só se decide sobre o que resta',
      'conjunction':
          'O pormenor torna uma história mais credível e menos provável',
      'conditional': 'O que te disseram muda as probabilidades',
      'independence': 'O acaso não tem memória',
      'coincidence': 'O raro é comum quando há muitas tentativas',
      'exponential': 'Ninguém tem intuição para o que duplica',
      'reflection': 'A resposta que chega primeiro é a que deves verificar',
      'simpson': 'Um todo pode pender para onde nenhuma parte pende',
      'estimation':
          'Parte o impossível de responder em coisas que consegues estimar',
      'computation': 'Um problema que consegues mesmo acabar',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveAsk(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'Quão comum era à partida?',
      'survivorship': 'O que nunca chegou aos dados?',
      'regression': 'É só um extremo a voltar ao normal?',
      'confirmation': 'O que provaria que me engano?',
      'anchoring': 'Que número veio primeiro?',
      'sampling': 'Quem foi contado?',
      'confounding': 'Que outra coisa poderia causar as duas?',
      'counterfactual': 'Comparado com quê?',
      'multipleComparisons': 'Quantas coisas se experimentaram?',
      'availability': 'É comum, ou só fácil de imaginar?',
      'sunkCost': 'O que falta decidir a partir daqui?',
      'conjunction': 'Cada pormenor torna-o menos provável?',
      'conditional': 'O que muda saber isso?',
      'independence': 'O último resultado muda o próximo?',
      'coincidence': 'Quantas oportunidades houve?',
      'exponential': 'O que acontece quando volta a duplicar?',
      'reflection': 'A primeira resposta é a certa?',
      'simpson': 'Todas as partes pendem para o mesmo lado?',
      'estimation': 'O que posso estimar pelo caminho?',
      'computation': 'Consigo calculá-lo passo a passo?',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String get purposeStepAbove => 'Um degrau acima';

  @override
  String get purposeStepAboveLine => 'Mais difícil do que costumas ler';

  @override
  String purposeThinTitle(String subject) {
    return 'O que menos lês: $subject';
  }

  @override
  String purposeThinLine(int percent, String subject) {
    return 'Leste $percent% de $subject, o que menos leste';
  }

  @override
  String get purposeOtherSide => 'O outro lado';

  @override
  String get purposeOtherSideLine =>
      'Escolheste um lado. Eis o melhor argumento contra';

  @override
  String purposeYouSaid(String side) {
    return 'Disseste $side';
  }

  @override
  String purposeCaseFor(String side) {
    return 'As razões do «$side»';
  }

  @override
  String get purposeMechanism => 'O mecanismo';

  @override
  String purposeMovingUpdated(String date) {
    return 'Atualizado a $date';
  }

  @override
  String get purposeMovingYears => 'Pode mudar daqui a uns anos';

  @override
  String get purposeMovingMonths => 'Pode mudar ainda este ano';

  @override
  String get purposeWhy => 'Ah, então é por isso';

  @override
  String get purposeWhyLine => 'Um mecanismo, explicado até fazer clique';

  @override
  String purposeWhyBand(int n) {
    return 'O porquê · $n min';
  }

  @override
  String get purposeMe => 'Sou eu';

  @override
  String get purposeMeLine => 'Coisas que fazes sem reparar';

  @override
  String get purposeMeFooter => 'Marca as cartas em que te reconheces.';

  @override
  String purposeMeMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas marcadas com «Sou eu».',
      one: 'Uma carta marcada com «Sou eu».',
    );
    return '$_temp0';
  }

  @override
  String get purposeAboutYou => 'Novo para mim, e sobre mim';

  @override
  String get purposeAboutYouLine =>
      'O teu corpo, a tua saúde, as tuas probabilidades';

  @override
  String get purposeHeadline => 'Num título';

  @override
  String get purposeHeadlineLine =>
      'Estudos e afirmações que soam melhor do que são';

  @override
  String get purposeTheClaim => 'A afirmação';

  @override
  String get purposeNumber => 'Num número';

  @override
  String get purposeNumberLine =>
      'Probabilidades e percentagens que pedem um segundo olhar';

  @override
  String get purposeOutOfWhat => 'De quantos?';

  @override
  String get purposeOffer => 'Numa oferta';

  @override
  String get purposeOfferLine => 'Preços, negócios e quem paga mesmo';

  @override
  String get purposeArgument => 'Numa discussão';

  @override
  String get purposeArgumentLine => 'Onde o raciocínio escorrega';

  @override
  String purposeKeepHeading(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'Uma pergunta que desmascara quase tudo isto',
      '2': 'Duas perguntas que desmascaram quase tudo isto',
      '3': 'Três perguntas que desmascaram quase tudo isto',
      '4': 'Quatro perguntas que desmascaram quase tudo isto',
      '5': 'Cinco perguntas que desmascaram quase tudo isto',
      'other': '$n perguntas que desmascaram quase tudo isto',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Dinheiro',
      'work': 'Trabalho e tempo',
      'clock': 'Tempo',
      'body': 'O teu corpo',
      'relationships': 'Relações',
      'belief': 'Aquilo em que acreditas',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeQuestion(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Estou a pagar pelo que uso mesmo?',
      'work': 'O que tornaria amanhã mais fácil de começar?',
      'clock': 'Para onde vai mesmo o meu tempo?',
      'body': 'O que sei sobre o meu corpo ainda é verdade?',
      'relationships': 'De que precisam mesmo as pessoas próximas de mim?',
      'belief': 'Até que ponto tenho a certeza, e porquê?',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeChip(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'Dinheiro',
      'work': 'Trabalho',
      'clock': 'Tempo',
      'body': 'Corpo',
      'relationships': 'Relações',
      'belief': 'Aquilo em que acredito',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get purposeLifeAsk => 'Sobre o que queres melhores perguntas?';

  @override
  String get purposeLifeFooter =>
      'Escolhe os que quiseres e as cartas sobre isso aparecem aqui.';

  @override
  String get purposeSpotTrick => 'Descobre o truque';

  @override
  String get purposeSpotTrickLine => 'Que pergunta o desmascararia?';

  @override
  String get purposePlayed => 'O que jogaste hoje';

  @override
  String get purposePlayedOff => 'pontos de desvio, em média';

  @override
  String get purposePlayedTricks => 'truques descobertos';

  @override
  String get purposePlayedAnswered => 'respondidas numa estante';

  @override
  String get purposePlayedFooter =>
      'As respostas dadas numa estante contam em «A tua viagem», como as de Hoje.';

  @override
  String purposeOf(int n, int of) {
    return '$n de $of';
  }

  @override
  String purposeSetRead(int n, int of) {
    return '$n de $of lidas';
  }

  @override
  String purposeSetDone(int n) {
    return 'Lidas as $n. Quando a estante voltar, juntam-se novas.';
  }

  @override
  String get purposeComplete => 'Completa';

  @override
  String get purposeStampsFooter => 'Cada carta que lês acrescenta o seu selo.';

  @override
  String get purposeSets => 'As tuas coleções';

  @override
  String get purposeSetsLine =>
      'Ler conta. Não precisas de responder para completar uma coleção.';

  @override
  String get purposeTomorrow => 'Amanhã nas estantes';

  @override
  String get purposeTomorrowLine =>
      'As estantes mudam todos os dias. Estas vêm a seguir';

  @override
  String get purposeEnd => 'Chegaste ao fim de Explorar';

  @override
  String get purposeEndLine => 'Até amanhã';

  @override
  String get betsRangeTitle => 'Aposta num intervalo';

  @override
  String get betsRangeLine => 'Quanto mais estreito, mais paga, se acertares';

  @override
  String betsRangeWidth(int w, int pts) {
    return '±$w · $pts pts';
  }

  @override
  String get betsBet => 'Apostar';

  @override
  String betsInRange(int pts, String said) {
    return 'Dentro: +$pts pontos. É $said.';
  }

  @override
  String betsMissedRange(String said) {
    return 'Falhaste: é $said.';
  }

  @override
  String get betsYourGuess => 'O teu palpite';

  @override
  String get betsAnsweredAlready => 'Já respondida';

  @override
  String get betsOpenCard => 'Abrir a carta';

  @override
  String betsWalletSays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Restam-te $n pontos hoje',
      one: 'Resta-te 1 ponto hoje',
      zero: 'Restam-te $n pontos hoje',
    );
    return '$_temp0';
  }

  @override
  String get betsSlipTitle => 'O teu boletim';

  @override
  String betsSlipToday(String points) {
    return '$points hoje';
  }

  @override
  String get betsSlipEmpty =>
      'Ainda não há apostas. Cada uma que fizeres aparece aqui.';

  @override
  String get betsSlipTipTwice =>
      'Vai estreito quando tens a certeza: paga o dobro.';

  @override
  String get betsSlipTipThrice =>
      'Vai estreito quando tens a certeza: paga o triplo.';

  @override
  String betsSlipTipTimes(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: 'Vai estreito quando tens a certeza: paga $times vezes mais.',
    );
    return '$_temp0';
  }

  @override
  String betsSlipNarrow(int right, int n) {
    return 'Apostas estreitas certas: $right de $n.';
  }

  @override
  String betsSlipSure(int right, int n, int pct) {
    return 'Acertaste $right de $n, com $pct% de certeza em média.';
  }

  @override
  String get betsRight => 'Certo';

  @override
  String get betsWrong => 'Errado';

  @override
  String betsOneIn(String n) {
    return '1 em $n';
  }

  @override
  String get betsOneInLabel => '1 em';

  @override
  String betsScore(int right, int steps) {
    return '$right de $steps';
  }

  @override
  String betsScoreSentence(int right, int steps) {
    return 'Acertaste $right de $steps.';
  }

  @override
  String get betsStakeTitle => 'Faz a tua aposta';

  @override
  String betsStakeLine(int points) {
    return '$points pontos por dia. Se ganhares, duplicas a aposta';
  }

  @override
  String get betsStakeLabel => 'Aposta';

  @override
  String betsBetN(int n) {
    return 'Apostar $n';
  }

  @override
  String get betsPickFirst => 'Escolhe uma primeiro';

  @override
  String get betsNotEnough => 'Pontos insuficientes';

  @override
  String betsWin(int n) {
    return 'Ganhas $n.';
  }

  @override
  String betsLose(int n) {
    return 'Perdes $n.';
  }

  @override
  String betsYouWereSure(int pct) {
    return 'Estavas $pct% seguro.';
  }

  @override
  String get betsFriendTitle => 'Aposta com um amigo';

  @override
  String get betsFriendLine =>
      'Envia uma pergunta e depois comparem os palpites';

  @override
  String get betsFriendNote =>
      'O teu palpite fica no teu telemóvel. A carta vai com a resposta, por isso pede primeiro o palpite do teu amigo.';

  @override
  String betsFriendNoteSaid(String said) {
    return 'Disseste $said. A carta vai com a resposta, por isso pede primeiro o palpite do teu amigo.';
  }

  @override
  String get betsFriendSend => 'Enviar a um amigo';

  @override
  String get betsFriendCopy => 'Copiar a pergunta';

  @override
  String get betsFriendCopied => 'Pergunta copiada';

  @override
  String get betsFriendAsk => 'E tu, o que dizes?';

  @override
  String get betsNumberTitle => 'O teu número';

  @override
  String get betsNumberLine => 'Acerta-o, fixa-o e vê por quanto falhaste';

  @override
  String get betsLock => 'Confirmar';

  @override
  String get betsSpotOn => 'Certeiro.';

  @override
  String betsCloseEnough(String by) {
    return 'Perto o suficiente: falhaste por $by.';
  }

  @override
  String betsOffBy(String by) {
    return 'Falhaste por $by.';
  }

  @override
  String get betsYou => 'tu';

  @override
  String get betsAnswer => 'resposta';

  @override
  String get betsBiggerTitle => 'Qual é maior?';

  @override
  String get betsBiggerLine => 'Dois números que podes calcular. Toca no maior';

  @override
  String get betsTapIfBigger => 'Toca se for maior';

  @override
  String get betsBiggerGotIt => 'Maior · acertaste';

  @override
  String get betsBigger => 'Maior';

  @override
  String get betsYourPick => 'A tua escolha';

  @override
  String get betsOr => 'ou';

  @override
  String get betsBiggerFoot =>
      'Cada número é a resposta de uma carta. Depois de escolheres, toca num para abrir a carta dele.';

  @override
  String betsBiggerScore(int right, int n) {
    return 'Acertaste $right de $n.';
  }

  @override
  String get betsCloserTitle => 'Cada vez mais perto';

  @override
  String betsCloserLine(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Dois passos de mais ou menos para chegar ao número',
      '3': 'Três passos de mais ou menos para chegar ao número',
      '4': 'Quatro passos de mais ou menos para chegar ao número',
      '5': 'Cinco passos de mais ou menos para chegar ao número',
      'other': '$steps passos de mais ou menos para chegar ao número',
    });
    return '$_temp0';
  }

  @override
  String betsCloserStart(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      '2': 'Dois passos para lá chegar.',
      '3': 'Três passos para lá chegar.',
      '4': 'Quatro passos para lá chegar.',
      '5': 'Cinco passos para lá chegar.',
      'other': '$steps passos para lá chegar.',
    });
    return '$_temp0';
  }

  @override
  String betsMoreOrLess(String v) {
    return 'Mais ou menos de $v?';
  }

  @override
  String betsStepOf(int at, int of) {
    return 'Passo $at de $of';
  }

  @override
  String get betsMore => 'Mais';

  @override
  String get betsLess => 'Menos';

  @override
  String betsCloserYesMore(String v) {
    return 'Certo: é mais de $v.';
  }

  @override
  String betsCloserYesLess(String v) {
    return 'Certo: é menos de $v.';
  }

  @override
  String betsCloserNoMore(String v) {
    return 'Errado: é mais de $v.';
  }

  @override
  String betsCloserNoLess(String v) {
    return 'Errado: é menos de $v.';
  }

  @override
  String betsCloserExact(String said) {
    return 'É exatamente $said.';
  }

  @override
  String betsCloserDone(String said, int right, int steps) {
    return 'É $said. Acertaste $right de $steps.';
  }

  @override
  String get betsMagnitudeTitle => 'Ordens de grandeza';

  @override
  String get betsMagnitudeLine => 'Dez, mil ou um milhão? Escolhe o tamanho';

  @override
  String get betsMagnitudeRight => 'Ordem de grandeza certa.';

  @override
  String betsMagnitudeOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Falhaste por $n ordens de grandeza.',
      one: 'Falhaste por 1 ordem de grandeza.',
      zero: 'Falhaste por $n ordens de grandeza.',
    );
    return '$_temp0';
  }

  @override
  String get betsDayTitle => 'A aposta do dia';

  @override
  String get betsDayLine => 'Confirma o teu palpite e vê por quanto falhaste';

  @override
  String get betsDayTag => 'Aposta do dia';

  @override
  String get betsDayTagSame => 'Aposta do dia · a mesma para todos';

  @override
  String get betsLockIn => 'Confirmar';

  @override
  String betsItIs(String said) {
    return 'É $said.';
  }

  @override
  String betsPointsOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Falhaste por $n pontos percentuais.',
      one: 'Falhaste por 1 ponto percentual.',
      zero: 'Certeiro.',
    );
    return '$_temp0';
  }

  @override
  String screensQuoted(String text) {
    return '«$text»';
  }

  @override
  String get screensExpertTitle => 'Pensa como um especialista';

  @override
  String get screensExpertLine =>
      'A pergunta que cada um deles faz sempre, e as cartas que precisam dela';

  @override
  String get screensExpertStatistician => 'Estatístico';

  @override
  String get screensExpertStatisticianAs => 'Pensa como um estatístico';

  @override
  String get screensExpertStatisticianAsks =>
      'Comparado com quê, e em quantos?';

  @override
  String get screensExpertEconomist => 'Economista';

  @override
  String get screensExpertEconomistAs => 'Pensa como um economista';

  @override
  String get screensExpertEconomistAsks => 'Quem paga, e do que abdica?';

  @override
  String get screensExpertHistorian => 'Historiador';

  @override
  String get screensExpertHistorianAs => 'Pensa como um historiador';

  @override
  String get screensExpertHistorianAsks => 'O que se sabia na altura?';

  @override
  String get screensExpertDoctor => 'Médico';

  @override
  String get screensExpertDoctorAs => 'Pensa como um médico';

  @override
  String get screensExpertDoctorAsks => 'Quão comum é, e que mais poderá ser?';

  @override
  String get screensExpertScientist => 'Cientista';

  @override
  String get screensExpertScientistAs => 'Pensa como um cientista';

  @override
  String get screensExpertScientistAsks =>
      'Como saberíamos se estivesse errado?';

  @override
  String get screensDotsTitle => 'Liga os pontos';

  @override
  String get screensDotsLine =>
      'Escolhe um tema para ver onde se cruza com os outros';

  @override
  String screensDotsMeets(int subjects, int cards) {
    String _temp0 = intl.Intl.pluralLogic(
      subjects,
      locale: localeName,
      other: 'Cruza-se com $subjects temas',
      one: 'Cruza-se com 1 tema',
      zero: 'Cruza-se com $subjects temas',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: 'em $cards cartas',
      one: 'em 1 carta',
      zero: 'em $cards cartas',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get screensDotsWhere => 'Onde se cruzam';

  @override
  String get screensDotsWhereLine => 'Uma pergunta, duas maneiras de a ver';

  @override
  String get screensAskTitle => 'O que queres perceber?';

  @override
  String get screensAskHint =>
      'Pergunta o que quiseres, ou escreve uma palavra';

  @override
  String get screensAskTry => 'Experimenta';

  @override
  String get screensAskClear => 'Apagar a pergunta';

  @override
  String screensAskFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas respondem',
      one: '1 carta responde',
      zero: '$n cartas respondem',
    );
    return '$_temp0';
  }

  @override
  String get screensAskNone => 'Ainda não há cartas sobre isso';

  @override
  String get screensAskNoneLine =>
      'Guarda a pergunta. Quando uma carta lhe responder, vai estar aqui, por baixo da pergunta.';

  @override
  String get screensAskKeep => 'Guardar a pergunta';

  @override
  String get screensAskKept => 'Guardada';

  @override
  String get screensAskedTitle => 'As perguntas que fizeste';

  @override
  String get screensAskedLine => 'E as cartas que lhes responderam';

  @override
  String get screensAskedAnswered => 'A resposta';

  @override
  String get screensAskedWaiting =>
      'Ainda nenhuma carta lhe responde. Quando houver uma, vai estar aqui.';

  @override
  String get screensAskedForget => 'Esquecer esta pergunta';

  @override
  String get screensAskedForgotten => 'Pergunta esquecida';

  @override
  String get screensWhyTitle => 'Continua a perguntar porquê';

  @override
  String get screensWhyLine => 'Cada resposta levanta a pergunta seguinte';

  @override
  String get screensWhyAsk => 'Porquê?';

  @override
  String screensWhyBottom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n porquês de profundidade.',
      one: '1 porquê de profundidade.',
      zero: '$n porquês de profundidade.',
    );
    return '$_temp0 Mais fundo não dá.';
  }

  @override
  String get screensWhyAgain => 'Recomeçar';

  @override
  String get screensWhyHoles => 'Mais tocas de coelho';

  @override
  String get screensWhyHolesLine => 'Cada uma desce uns quantos porquês';

  @override
  String screensWhyCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n porquês',
      one: '1 porquê',
      zero: '$n porquês',
    );
    return '$_temp0';
  }

  @override
  String get screensWhyDeeper => 'Ir mais fundo';

  @override
  String screensWhySource(String source) {
    return 'Fonte: $source';
  }

  @override
  String screensWhyDepth(int at, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      at,
      locale: localeName,
      other: '$at porquês',
      one: '1 porquê',
      zero: '$at porquês',
    );
    return '$_temp0 de $of';
  }

  @override
  String get screensTimeTitle => 'Através do tempo';

  @override
  String get screensTimeLine =>
      'Uma época de cada vez, até este ano. Arrasta para viajar';

  @override
  String get screensTimeCaption =>
      'Anos atrás. Cada traço recua dez vezes mais.';

  @override
  String get screensTimeNow => 'Hoje';

  @override
  String get screensTimeEarlier => 'Mais atrás';

  @override
  String get screensTimeLater => 'Mais perto de hoje';

  @override
  String get screensEraAncient => 'O mundo antigo';

  @override
  String get screensEraAncientWhen => 'Antes de 500';

  @override
  String get screensEraMedieval => 'A Idade Média';

  @override
  String get screensEraMedievalWhen => 'De 500 a 1500';

  @override
  String get screensEraEarlyModern => 'A Idade Moderna';

  @override
  String get screensEraEarlyModernWhen => 'De 1500 a 1800';

  @override
  String get screensEraNineteenth => 'O século XIX';

  @override
  String get screensEraNineteenthWhen => 'De 1800 a 1900';

  @override
  String get screensEraTwentieth => 'O século passado';

  @override
  String get screensEraTwentiethWhen => 'De 1900 a 2000';

  @override
  String get screensEraRecent => 'Este século';

  @override
  String get screensEraRecentWhen => 'Desde 2000';

  @override
  String get screensMindTitle => 'Muda de ideias';

  @override
  String get screensMindLine =>
      'Diz o que pensas antes de ler, e outra vez depois';

  @override
  String get screensMindClaim => 'Afirmação';

  @override
  String get screensMindBefore => 'Antes de ler';

  @override
  String get screensMindTap => 'Toca onde te situas';

  @override
  String get screensMindKnow => 'O que sabemos';

  @override
  String get screensMindNow => 'E agora?';

  @override
  String get screensMindAgain => 'Toca outra vez';

  @override
  String screensMindLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '0': 'Discordo totalmente',
      '1': 'Discordo',
      '2': 'Não sei',
      '3': 'Concordo',
      'other': 'Concordo totalmente',
    });
    return '$_temp0';
  }

  @override
  String screensMindToward(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Deste $n passos em direção às provas.',
      one: 'Deste 1 passo em direção às provas.',
      zero: 'Deste $n passos em direção às provas.',
    );
    return '$_temp0';
  }

  @override
  String get screensMindSame => 'Igual a antes. Uma carta é só uma carta.';

  @override
  String get screensMindAlready =>
      'Já estavas do lado das provas antes de as leres.';

  @override
  String get screensMindAway =>
      'Afastaste-te das provas. Vale uma segunda leitura.';

  @override
  String get screensMindFirst =>
      'Primeiro diz o que pensas. Um toque, antes de ler.';

  @override
  String screensMindChanged(int changed, int total) {
    return 'Mudaste de ideias em $changed de $total.';
  }

  @override
  String get screensMindFoot =>
      'Uma ideia que muda é uma carta que fez o seu trabalho.';

  @override
  String get screensSayTitle => 'Diz isto hoje à noite';

  @override
  String get screensSayLine =>
      'Uma frase para levar ao jantar. Toca quando a disseres';

  @override
  String get screensSayTonight => 'A frase desta noite';

  @override
  String get screensSaySaid => 'Já a disse';

  @override
  String get screensSayDone => 'Dita';

  @override
  String screensSayWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Disseste $n frases esta semana.',
      one: 'Disseste 1 frase esta semana.',
      zero: 'Ainda nada dito esta semana.',
    );
    return '$_temp0';
  }

  @override
  String get screensSayCounts =>
      'Cada frase que dizes também conta para o Top da semana.';

  @override
  String get screensFrontName => 'The Astute';

  @override
  String get screensFrontEdition => 'Edição de hoje';

  @override
  String get screensFrontSame => 'Igual para todos';

  @override
  String get screensFrontLead => 'Manchete';

  @override
  String get screensFrontNumbers => 'Em números';

  @override
  String get screensFrontCorrections => 'Correções';

  @override
  String get screensFrontPuzzle => 'O enigma do dia';

  @override
  String get screensFrontEnd => 'Esta é a edição de hoje';

  @override
  String get screensFrontTomorrow => 'A de amanhã sai de manhã';

  @override
  String exploreDayRead(int read, int of) {
    return 'Hoje: $read de $of lidas';
  }

  @override
  String exploreDayLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'faltam $n',
      one: 'falta 1',
      zero: 'faltam $n',
    );
    return '$_temp0';
  }

  @override
  String get exploreDayDone => 'todas lidas';

  @override
  String get exploreDayOpen => 'Ir para as cartas de hoje';

  @override
  String get exploreGameNone =>
      'Agora não há nada para jogar aqui. Volta amanhã.';

  @override
  String get challengesTitle => 'Desafios';

  @override
  String get challengesLine =>
      'Exercícios breves de juízo e estimativa, de poucos minutos cada.';

  @override
  String challengesPage(int n, int of) {
    return 'Página $n de $of';
  }

  @override
  String get gamePlay => 'Começar';

  @override
  String get sixtyRules =>
      'Oito afirmações, verdadeiras ou falsas, num minuto. Mede o teu juízo sob pressa, que é como julgamos quase tudo o que lemos.';

  @override
  String get sixtyReview => 'As oito afirmações';

  @override
  String get gameRight => 'Certo';

  @override
  String get gameWrong => 'Errado';

  @override
  String get gameUnanswered => 'Sem resposta';

  @override
  String get gameNext => 'Próximo desafio';

  @override
  String sixtyShareHead(String date) {
    return 'Astute · Sessenta segundos · $date';
  }

  @override
  String sixtyShareScore(int n, int of, int s) {
    return '$n de $of certas · $s s';
  }

  @override
  String sixtySecondsLeftLabel(int s) {
    String _temp0 = intl.Intl.pluralLogic(
      s,
      locale: localeName,
      other: 'Faltam $s segundos',
      one: 'Falta 1 segundo',
      zero: 'Faltam $s segundos',
    );
    return '$_temp0';
  }

  @override
  String get gameReview => 'As cartas';

  @override
  String get gameTomorrow => 'Nova ronda amanhã';

  @override
  String get gameContinue => 'Continuar';

  @override
  String gameShareHead(String game, String date) {
    return 'Astute · $game · $date';
  }

  @override
  String gameShareScore(int n, int of) {
    return 'Pontuação: $n de $of';
  }

  @override
  String gameCardsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas hoje',
      one: '1 carta hoje',
      zero: '$n cartas hoje',
    );
    return '$_temp0';
  }

  @override
  String get gameAllRight => 'Todas certas.';

  @override
  String gamePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pontos',
      one: '1 ponto',
      zero: '$n pontos',
    );
    return '$_temp0';
  }

  @override
  String get gameSeeResult => 'Ver como correu';

  @override
  String get gameNextCard => 'Seguinte';

  @override
  String get spotOnce => 'Uma escolha por dia';

  @override
  String get spotGotIt => 'Encontraste a falsa.';

  @override
  String get spotMissedIt => 'Essa não: é verdadeira.';

  @override
  String get tfRules =>
      'Afirmações em que a maioria erra. Diz verdadeiro ou falso e depois lê porquê. Mede o juízo: distinguir o que é verdade do que só parece óbvio.';

  @override
  String get inOrderTitle => 'Por ordem';

  @override
  String get inOrderRules =>
      'Quatro momentos das cartas, sem o ano, para pôr pela ordem em que aconteceram. Mede o teu sentido de cronologia, a primeira prova de qualquer explicação: uma causa vem antes do seu efeito.';

  @override
  String get inOrderFirst => 'Toca no momento que veio primeiro.';

  @override
  String get inOrderNext => 'Agora no que veio a seguir.';

  @override
  String get inOrderReady => 'Tudo no lugar.';

  @override
  String get inOrderCheck => 'Verificar a ordem';

  @override
  String inOrderPlaced(int n) {
    return 'Na posição $n';
  }

  @override
  String inOrderYours(int n) {
    return 'A tua posição: $n';
  }

  @override
  String get inOrderPerfect => 'Tudo no sítio certo.';

  @override
  String get timeGap => 'um ano em falta';

  @override
  String get whatYearTitle => 'Que ano?';

  @override
  String get whatYearRules =>
      'Três momentos, sem o ano. Marca o ano de cada um: quanto mais perto, mais pontos, até dez. Mede o teu sentido de quando as coisas aconteceram.';

  @override
  String whatYearPoints(int n, int of) {
    return '$n de $of pontos';
  }

  @override
  String get whatYearPerfect => 'Todos os anos certinhos.';

  @override
  String whatYearOffInAll(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anos de diferença no total.',
      one: '1 ano de diferença no total.',
      zero: '$n anos de diferença no total.',
    );
    return '$_temp0';
  }

  @override
  String whatYearSaid(String guess, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'Disseste $guess · $points pontos',
      one: 'Disseste $guess · 1 ponto',
    );
    return '$_temp0';
  }

  @override
  String whatYearOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anos de diferença',
      one: '1 ano de diferença',
      zero: '$n anos de diferença',
    );
    return '$_temp0';
  }

  @override
  String whatYearEarlier(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anos antes',
      one: '1 ano antes',
      zero: '$n anos antes',
    );
    return '$_temp0';
  }

  @override
  String whatYearLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n anos depois',
      one: '1 ano depois',
      zero: '$n anos depois',
    );
    return '$_temp0';
  }

  @override
  String get whatYearDial => 'Ano';

  @override
  String get beforeAfterTitle => 'Antes ou depois?';

  @override
  String get beforeAfterRules =>
      'Seis momentos, um a seguir ao outro. Diz se cada um aconteceu antes ou depois do de cima. Mede o teu sentido de sequência.';

  @override
  String get beforeAfterBefore => 'Antes';

  @override
  String get beforeAfterAfter => 'Depois';

  @override
  String beforeAfterAsk(String year) {
    return 'Antes ou depois de $year?';
  }

  @override
  String beforeAfterSaidBefore(String year) {
    return 'Disseste: antes de $year';
  }

  @override
  String beforeAfterSaidAfter(String year) {
    return 'Disseste: depois de $year';
  }

  @override
  String get beforeAfterStart => 'Foi aqui que começou';

  @override
  String get beforeAfterPerfect => 'Nem um fora do sítio.';

  @override
  String biggerPairsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pares hoje',
      one: '1 par hoje',
      zero: '$n pares hoje',
    );
    return '$_temp0';
  }

  @override
  String get sixtySkill => 'Intuição';

  @override
  String get spotSkill => 'Discernimento';

  @override
  String get tfSkill => 'Juízo';

  @override
  String get biggerSkill => 'Proporção';

  @override
  String get closerSkill => 'Estimativa';

  @override
  String get magnitudeSkill => 'Escala';

  @override
  String get rangeSkill => 'Calibração';

  @override
  String get stakeSkill => 'Convicção';

  @override
  String get numberSkill => 'Precisão';

  @override
  String get inOrderSkill => 'Cronologia';

  @override
  String get whatYearSkill => 'Datação';

  @override
  String get beforeAfterSkill => 'Sequência';

  @override
  String get sixtyAsks => 'Oito afirmações contra o relógio.';

  @override
  String get spotAsks => 'Quatro afirmações, uma delas falsa.';

  @override
  String get tfAsks => 'Afirmações em que quase todos erram.';

  @override
  String get biggerAsks => 'Dois números. Qual é maior?';

  @override
  String get closerAsks => 'Aproxima-te de um número, passo a passo.';

  @override
  String get magnitudeAsks => 'Encontra a potência de dez certa.';

  @override
  String get rangeAsks => 'Um intervalo com a largura certa.';

  @override
  String get stakeAsks => 'Aposta pontos conforme a tua certeza.';

  @override
  String get numberAsks => 'Compromete-te com um só número.';

  @override
  String get inOrderAsks => 'Quatro momentos, do mais antigo.';

  @override
  String get whatYearAsks => 'Situa um momento no seu ano.';

  @override
  String get beforeAfterAsks => 'Cada momento face ao anterior.';

  @override
  String get challengeBest => 'Recorde';

  @override
  String get challengeToday => 'Hoje';

  @override
  String get challengeAccuracy => 'Acerto';

  @override
  String get challengeTime => 'Tempo';

  @override
  String challengeSeconds(int s) {
    return '$s s';
  }

  @override
  String get challengePersonalBest => 'Recorde pessoal';

  @override
  String challengeAboveChance(int n, int of) {
    return 'Acima do acaso: só a adivinhar acerta-se em média $n de $of.';
  }

  @override
  String challengeAtChance(int n, int of) {
    return 'Ao nível do acaso: só a adivinhar acerta-se em média $n de $of.';
  }

  @override
  String challengeBelowChance(int n, int of) {
    return 'Abaixo do acaso: só a adivinhar acerta-se em média $n de $of.';
  }

  @override
  String sixtyUnanswered(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'O tempo acabou com $n afirmações sem resposta.',
      one: 'O tempo acabou com uma afirmação sem resposta.',
    );
    return '$_temp0';
  }

  @override
  String get challengeAgain => 'Repetir';

  @override
  String get spotRules =>
      'Quatro afirmações: três são verdadeiras e uma é falsa. Encontra a falsa. Mede o quão bem distingues uma afirmação fundada de uma que só parece certa.';

  @override
  String get spotAsk => 'Toca na afirmação que achas que é falsa.';

  @override
  String get biggerRules =>
      'Dois números, cada um a resposta à pergunta de uma carta. Toca no que achas que é maior. Mede o teu sentido de proporção.';

  @override
  String get biggerAsk => 'Toca na carta cuja resposta é maior.';

  @override
  String biggerRight(String big, String small) {
    return 'Certo: $big é mais do que $small.';
  }

  @override
  String biggerWrong(String big, String small) {
    return 'Errado: $big é mais do que $small.';
  }

  @override
  String get closerRules =>
      'Aproxima-te de uma percentagem passo a passo: de cada vez, diz se está acima ou abaixo do meio do que resta. Mede a tua capacidade de estimativa.';

  @override
  String closerDoneSteps(String said, int right, int steps) {
    return 'É $said: acertaste $right de $steps passos.';
  }

  @override
  String closerExactSteps(String said, int right, int steps) {
    return 'É exatamente $said: acertaste $right de $steps passos.';
  }

  @override
  String closerStepsRight(int right, int steps) {
    return 'Acertaste $right de $steps passos.';
  }

  @override
  String get magnitudeRules =>
      'Dez, mil ou um milhão? Escolhe a potência de dez mais próxima da resposta. Mede o teu sentido de escala, que conta mais do que os algarismos exatos.';

  @override
  String get rangeRules =>
      'Fixa a tua estimativa e depois um intervalo à volta: quanto mais estreito, mais paga se a resposta cair dentro. Mede a calibração: saber quanto sabes.';

  @override
  String rangeOption(int w, int pts) {
    return '±$w · paga $pts';
  }

  @override
  String rangeIn(String said, int pts) {
    String _temp0 = intl.Intl.pluralLogic(
      pts,
      locale: localeName,
      other: 'É $said: dentro do teu intervalo, +$pts pontos.',
      one: 'É $said: dentro do teu intervalo, +1 ponto.',
    );
    return '$_temp0';
  }

  @override
  String rangeOut(String said) {
    return 'É $said: fora do teu intervalo.';
  }

  @override
  String stakeRules(int points) {
    return 'Escolhe uma resposta e aposta pontos nela, de $points por dia: se acertares, a aposta duplica; se não, perde-la. Mede a convicção: apostar no que sabes, e só nisso.';
  }

  @override
  String stakeWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Certo: ganhas $n pontos.',
      one: 'Certo: ganhas 1 ponto.',
      zero: 'Certo: ganhas $n pontos.',
    );
    return '$_temp0';
  }

  @override
  String stakeLost(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Errado: perdes $n pontos.',
      one: 'Errado: perdes 1 ponto.',
      zero: 'Errado: perdes $n pontos.',
    );
    return '$_temp0';
  }

  @override
  String get numberRules =>
      'Define um único número com os botões e fixa-o. Mede a precisão: quão perto chegas quando tens de te comprometer com um número.';

  @override
  String tfRightIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Certo: é verdadeiro.',
      'other': 'Certo: é falso.',
    });
    return '$_temp0';
  }

  @override
  String tfWrongIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': 'Errado: é verdadeiro.',
      'other': 'Errado: é falso.',
    });
    return '$_temp0';
  }

  @override
  String inOrderTold(int n, int of) {
    return '$n de $of no lugar certo.';
  }

  @override
  String get whatYearYours => 'O teu ano';

  @override
  String get whatYearExactly => 'O ano exato';

  @override
  String beforeAfterRight(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Certo: foi em $year, antes de $above.',
      'other': 'Certo: foi em $year, depois de $above.',
    });
    return '$_temp0';
  }

  @override
  String beforeAfterWrong(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': 'Errado: foi em $year, antes de $above.',
      'other': 'Errado: foi em $year, depois de $above.',
    });
    return '$_temp0';
  }

  @override
  String get challengeAnswer => 'Resposta';

  @override
  String get challengeYouSaid => 'Disseste';

  @override
  String get challengePoints => 'Pontos';

  @override
  String get challengeThisRound => 'Esta ronda';

  @override
  String get challengeLeftToday => 'Restam hoje';

  @override
  String exploreSubjectLevel(String subject, int n) {
    return '$subject, nível $n';
  }

  @override
  String exploreBecauseSaved(String question) {
    return 'Porque guardaste “$question”';
  }

  @override
  String get todaySeeAgain => 'Ver de novo';

  @override
  String get todaySeeAgainHint =>
      'As cartas de hoje outra vez, em grande, desde a primeira';

  @override
  String get yourFiveFromToday => 'As tuas cinco de hoje';

  @override
  String get dayMomentTitle => 'Dia concluído.';

  @override
  String get dayMomentLater => 'Mais tarde';

  @override
  String get yourDayCard => 'O teu dia';

  @override
  String get tuneTitle => 'Afina a tua mistura';

  @override
  String get tuneEntryLine => 'Quanto de cada tema, e que partes';

  @override
  String get tuneLearned =>
      'Já ajustado pelas cartas de que gostaste e que descartaste. Desliza para mudar.';

  @override
  String get tuneFresh => 'Desliza um tema para ver mais ou menos dele.';

  @override
  String get tuneHowMuch => 'Quanto de cada um';

  @override
  String get tuneInsideLine =>
      'As partes de que mais gostaste vêm primeiro. Toca numa para a saltar, mantém premida para ver o que tem.';

  @override
  String get tuneSave => 'Guardar';

  @override
  String get tuneHoldHint =>
      'Mantém premido um género para abrir os temas lá dentro';

  @override
  String get shareDayTitle => 'Partilha o teu dia';

  @override
  String get shareDayRead => 'Cinco cartas, lidas';

  @override
  String get shareDayTurn => 'Cinco cartas por dia. É a tua vez.';

  @override
  String shareDaySure(int n) {
    return '$n% de certeza';
  }

  @override
  String get shareDayHeadline => 'As cinco de hoje';

  @override
  String get shareFormatCover => 'Capa';

  @override
  String get shareFormatList => 'Lista';

  @override
  String get shareFormatStory => 'Story';

  @override
  String crowdGotRight(int n) {
    return '$n% dos leitores acertaram';
  }

  @override
  String crowdGotWrong(int n) {
    return '$n% dos leitores também erraram';
  }

  @override
  String get challengeFriend => 'Desafia um amigo';

  @override
  String get challengeLine => 'Consegues acertar esta?';

  @override
  String pathFree(int n) {
    return '$n grátis';
  }

  @override
  String pathMoreTitle(int n) {
    return 'Mais $n neste curso.';
  }

  @override
  String get pathMoreLine =>
      'Cada curso inteiro, da carta mais fácil à mais difícil, e uma fila nova todas as semanas.';

  @override
  String get pathMoreGo => 'Ler o curso inteiro';

  @override
  String get paywallPathsTitle => 'Cada curso, inteiro.';

  @override
  String get paywallPathsMark => 'inteiro.';

  @override
  String get paywallPathsLine =>
      'O teu primeiro curso é grátis, inteiro. Com Astute+, todos.';

  @override
  String get widgetAskTitle =>
      'A primeira carta de amanhã, no teu ecrã principal.';

  @override
  String get widgetAskLine =>
      'Uma carta nova todas as manhãs sem abrir a app, e a tua sequência ao lado.';

  @override
  String get widgetAskStepHold =>
      'Toca sem soltar num espaço vazio do ecrã principal.';

  @override
  String get widgetAskStepAppleAdd =>
      'Toca em Editar e depois em Adicionar widget.';

  @override
  String get widgetAskStepApplePick =>
      'Procura a Astute, escolhe um tamanho e toca em Adicionar widget.';

  @override
  String get widgetAskStepAndroidAdd => 'Toca em Widgets.';

  @override
  String get widgetAskStepAndroidPick =>
      'Procura a Astute, toca sem soltar num widget e arrasta-o para o sítio.';

  @override
  String get widgetAskLockScreen =>
      'Também no ecrã bloqueado: toca sem soltar e depois em Personalizar.';

  @override
  String get widgetAskPin => 'Adicionar ao ecrã principal';

  @override
  String get widgetAskGotIt => 'Percebi';

  @override
  String get widgetAskNotNow => 'Agora não';

  @override
  String pathCardOf(int n, int total) {
    return 'Carta $n de $total';
  }

  @override
  String get pathDoorNext => 'Seguinte no curso';

  @override
  String get shareSendCard => 'Enviar a carta';

  @override
  String get shareAsImage => 'Como imagem';

  @override
  String get shareCopyLink => 'Copiar link';

  @override
  String get shareTargetMessages => 'Mensagens';

  @override
  String get shareCopied => 'Copiado';

  @override
  String get shareAnswerNote =>
      'O teu amigo vê primeiro a pergunta. A resposta está a um toque, na página da carta.';

  @override
  String get shareWhichSide => 'De que lado estás?';

  @override
  String get rereadRight => 'Da primeira vez acertaste.';

  @override
  String get rereadWrong => 'Da primeira vez falhaste.';

  @override
  String betsDayShareLine(int off) {
    String _temp0 = intl.Intl.pluralLogic(
      off,
      locale: localeName,
      other: 'falhei por $off pontos',
      one: 'falhei por 1 ponto',
      zero: 'acertei em cheio',
    );
    return 'A aposta do dia no Astute: $_temp0. Fazes melhor?';
  }

  @override
  String get playTheCard => 'Jogar a carta';

  @override
  String get openTheCard => 'Abrir a carta';

  @override
  String get perkPathsTitle => 'Cada curso, inteiro';

  @override
  String get perkPathsLine =>
      'O teu primeiro curso é grátis, inteiro. Com Astute+, todos.';

  @override
  String get journeyStrongest => 'Ponto forte';

  @override
  String get journeyMostMissed => 'O que mais falhas';

  @override
  String journeyRightShare(String pct) {
    return '$pct certas';
  }

  @override
  String get journeyChangedMind => 'Mudaste de ideias';

  @override
  String get journeyNewToYou => 'Novo para ti';

  @override
  String journeyReactedOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'de $n cartas que perguntaram',
      one: 'de 1 carta que perguntou',
      zero: 'de $n cartas que perguntaram',
    );
    return '$_temp0';
  }

  @override
  String journeyKnewAlready(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n já sabias',
      one: '1 já sabias',
      zero: '$n já sabias',
    );
    return '$_temp0';
  }

  @override
  String get storyLabTitle => 'A tua viagem, como uma história';

  @override
  String get storyLabNote => 'Versão nova · em teste, só TestFlight';

  @override
  String get storyChapterWeek => 'Esta semana';

  @override
  String get storyChapterWhere => 'Onde estás';

  @override
  String get storyChapterReason => 'Como raciocinas';

  @override
  String get storyChapterPractice => 'Pratica';

  @override
  String get storyChapterStory => 'A tua história';

  @override
  String get journeyChapterKnow => 'O que sabes';

  @override
  String get journeyChapterHabits => 'Os teus hábitos';

  @override
  String get journeyChapterCoach => 'Uma nota sobre ti';

  @override
  String get coachTeaser =>
      'Como raciocinas esta semana, escrito pela IA quando o pedes: o que correu bem, a armadilha a evitar, o que experimentar a seguir.';

  @override
  String get coachRead => 'Ler a nota desta semana';

  @override
  String storyHeadlineSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nas respostas dadas com certeza, acertaste $n vezes em 10.',
      one: 'Nas respostas dadas com certeza, acertaste 1 vez em 10.',
      zero: 'Nas respostas dadas com certeza, acertaste $n vezes em 10.',
    );
    return '$_temp0';
  }

  @override
  String get storyBetter => 'Melhor do que na semana passada.';

  @override
  String get storyWorse => 'Um pouco menos do que na semana passada.';

  @override
  String storyHeadlineStreak(int n) {
    return '$n dias seguidos. Não percas o fio.';
  }

  @override
  String storyHeadlineStrong(String subject, String pct) {
    return 'Em $subject acertas $pct das vezes.';
  }

  @override
  String storyHeadlineRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas lidas. A viagem começa aqui.',
      one: 'Uma carta lida. A viagem começa aqui.',
      zero: 'A tua primeira carta está à espera.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadWeek(int n, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas lidas',
      one: 'Uma carta lida',
    );
    String _temp1 = intl.Intl.pluralLogic(
      week,
      locale: localeName,
      other: '$week esta semana.',
      one: 'uma esta semana.',
      zero: 'nenhuma ainda esta semana.',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String storyHeadlineReadAllWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas lidas, todas esta semana.',
      one: 'Uma carta lida até agora.',
    );
    return '$_temp0';
  }

  @override
  String storySaidRight(String sure, String right) {
    return 'A tua certeza: $sure. Acertas $right das vezes.';
  }

  @override
  String storySaidRightToGo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Mais $n respostas a dizer quão certo estás, e passa a ser medido.',
      one: 'Mais uma resposta a dizer quão certo estás, e passa a ser medido.',
    );
    return '$_temp0';
  }

  @override
  String storyOverconfident(String subject, int points) {
    return 'Onde confias demais: $subject, por $points pontos.';
  }

  @override
  String get storyUnlock => 'Ver com o Astute+';

  @override
  String storyPracticeMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'As $n que erraste com certeza',
      one: 'A que erraste com certeza',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeChanged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'As $n que te fizeram mudar de ideias',
      one: 'A carta que te fez mudar de ideias',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeBlind(String subject) {
    return '5 cartas novas de $subject';
  }

  @override
  String get storyPracticeNone =>
      'Ainda nada para praticar: responde a algumas cartas e aparece.';

  @override
  String get storyFirstCard => 'Primeira carta';

  @override
  String storyReached(String level) {
    return 'Alcançado: $level';
  }

  @override
  String storyBestStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Melhor sequência: $n dias',
      one: 'Melhor sequência: 1 dia',
      zero: 'Melhor sequência: $n dias',
    );
    return '$_temp0';
  }

  @override
  String storyCardsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas lidas',
      one: '1 carta lida',
      zero: '$n cartas lidas',
    );
    return '$_temp0';
  }

  @override
  String get storyToday => 'Hoje';

  @override
  String get storySeePath => 'Ver o caminho';

  @override
  String exploreFreshCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas novas no topo',
      one: '1 carta nova no topo',
      zero: '$n cartas novas no topo',
    );
    return '$_temp0';
  }

  @override
  String get exploreUpToDate => 'Estás em dia: por agora nada de novo.';

  @override
  String get deeperTitle => 'Aprofundar';

  @override
  String get deeperSimple => 'Explica-me de forma simples';

  @override
  String get deeperWhy => 'Porque importa';

  @override
  String get deeperSides => 'Os dois lados';

  @override
  String get deeperExample => 'Um exemplo do dia a dia';

  @override
  String get deeperQuiz => 'Põe-me à prova com um caso novo';

  @override
  String get deeperQuizRight => 'Certo.';

  @override
  String get deeperQuizWrong => 'Não exatamente.';

  @override
  String get mathsDailySolve => 'Resolve-o';

  @override
  String get mathsDailySolved => 'Resolvido';

  @override
  String get mathsDailyMissed => 'Desta vez não';

  @override
  String get mathsDailyTomorrow => 'Amanhã há outro';

  @override
  String get mathsDailyAnother => 'Outro como este';

  @override
  String goalShelf(String goal) {
    return 'Serve-te para: $goal';
  }

  @override
  String get goalDecide => 'Decisões do dia a dia';

  @override
  String get goalPeople => 'As pessoas';

  @override
  String get goalBusiness => 'Trabalho e negócios';

  @override
  String get goalMoney => 'Dinheiro e compras';

  @override
  String get goalHealth => 'Saúde';

  @override
  String get goalDecideLine =>
      'Escolhas, riscos e probabilidades, sem palpites.';

  @override
  String get goalNews => 'Notícias e redes sociais';

  @override
  String get goalNewsLine => 'Títulos, estatísticas e posts: o que se aguenta.';

  @override
  String get goalPeopleLine =>
      'Quem te quer convencer, e como te fazeres entender.';

  @override
  String get goalBusinessLine =>
      'Negociações, incentivos e os números por trás de uma ideia.';

  @override
  String get goalMoneyLine =>
      'Preços, promoções, juros: as armadilhas de um negócio.';

  @override
  String get goalHealthLine =>
      'Dietas, curas e estudos: o que dizem as provas.';

  @override
  String mathsDailyStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias seguidos',
      one: '1 dia seguido',
      zero: '$n dias seguidos',
    );
    return '$_temp0';
  }

  @override
  String get deeperYourTake => 'A tua ideia, analisada';

  @override
  String get deeperYourTakeHint => 'Escreve o que pensas sobre isto…';

  @override
  String get deeperAnalyse => 'Analisar';

  @override
  String get deeperAsk => 'Pergunta sobre esta carta';

  @override
  String get deeperAskHint => 'A tua pergunta…';

  @override
  String get deeperSend => 'Perguntar';

  @override
  String get deeperSource => 'Fonte';

  @override
  String get deeperOpenSource => 'Abrir o original';

  @override
  String get deeperAiNote => 'Responde uma IA: pode errar.';

  @override
  String get deeperBusy => 'A pensar…';

  @override
  String get deeperTomorrow => 'Por hoje chega: amanhã há mais.';

  @override
  String get deeperTryAgain => 'Não chegou. Tenta outra vez daqui a pouco.';

  @override
  String get deeperUnavailable =>
      'Indisponível neste momento. Tenta mais tarde.';

  @override
  String get deeperPaused =>
      'As respostas estão em pausa por hoje. Voltam amanhã.';

  @override
  String newsOutlets(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n órgãos',
      one: '1 órgão',
      zero: '$n órgãos',
    );
    return '$_temp0';
  }

  @override
  String newsHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Há $n h',
      zero: 'Agora mesmo',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Há $n dias',
      one: 'Ontem',
    );
    return '$_temp0';
  }

  @override
  String get newsWorld => 'Mundo';

  @override
  String get newsKeyPoints => 'Pontos-chave';

  @override
  String get newsBehind => 'Por trás da notícia';

  @override
  String get newsMeansForYou => 'O que significa para ti';

  @override
  String get newsMeans => 'O que significa';

  @override
  String get newsHappenedBefore => 'Já aconteceu antes';

  @override
  String get newsSources => 'Fontes';

  @override
  String get newsMadeFrom =>
      'Escrito pelo Astute a partir destas notícias, e verificado com elas.';

  @override
  String get newsWhyItMatters => 'Porque importa';

  @override
  String get deeperDeclined => 'A esta não consegue responder.';

  @override
  String get deeperPlusOnly => 'Com o Astute+';

  @override
  String get deeperSimpleLead =>
      'A ideia da carta, como a contarias a uma criança curiosa de dez anos.';

  @override
  String get deeperSidesLead =>
      'Os argumentos mais fortes de cada lado, e o que resolveria a questão.';

  @override
  String get deeperExampleLead =>
      'Um momento de um dia qualquer em que esta ideia aparece.';

  @override
  String get deeperQuizLead =>
      'Um caso que a carta não menciona: uma pergunta, três respostas.';

  @override
  String get deeperYourTakeLead =>
      'O que se aguenta no teu raciocínio, onde falha, e uma pergunta para o pôr à prova.';

  @override
  String get deeperAskLead =>
      'Tudo o que a carta te deixou com vontade de perguntar.';

  @override
  String get deeperSideA => 'Um lado';

  @override
  String get deeperSideB => 'O outro lado';

  @override
  String get deeperVersus => 'VS';

  @override
  String get deeperRetry => 'Tentar de novo';

  @override
  String get deeperSimpleGo => 'Explica-me';

  @override
  String get deeperSidesGo => 'Mostra-me os dois lados';

  @override
  String get deeperExampleGo => 'Dá-me um exemplo';

  @override
  String get deeperQuizGo => 'Põe-me à prova';

  @override
  String get bookOfTheWeek => 'Livro da semana';

  @override
  String bookIdeas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ideias',
      one: '1 ideia',
      zero: '$n ideias',
    );
    return '$_temp0';
  }

  @override
  String bookMoreTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais $n ideias deste livro',
      one: 'Mais uma ideia deste livro',
    );
    return '$_temp0';
  }

  @override
  String get bookMoreLine =>
      'O livro inteiro com o Astute+, e todas as semanas livros novos grátis.';

  @override
  String get bookMoreGo => 'Ler o livro inteiro';

  @override
  String bookMinutes(int n) {
    return '$n min';
  }

  @override
  String get bookStart => 'Começar a ler';

  @override
  String get bookContinue => 'Continuar';

  @override
  String get bookAgain => 'Ler outra vez';

  @override
  String get bookTheIdeas => 'As ideias';

  @override
  String get bookRecommendedBy => 'Recomendado por';

  @override
  String get bookFreeThisWeek => 'Grátis esta semana';

  @override
  String get booksSeeAll => 'Ver todos';

  @override
  String get booksLibraryTitle => 'Todos os livros';

  @override
  String get bookDoneTitle => 'Livro terminado';

  @override
  String bookDoneLine(int ideas, int minutes) {
    return '$ideas grandes ideias, em $minutes minutos.';
  }

  @override
  String bookDoneCount(int count) {
    return 'Livros terminados: $count';
  }

  @override
  String get bookDoneNext => 'Próximo livro';

  @override
  String get bookDoneGo => 'Abrir';

  @override
  String bookRetold(String title, String author) {
    return 'As ideias de $title, de $author, contadas por palavras do Astute. Para o livro inteiro, procura-o numa livraria.';
  }

  @override
  String get foundersTitle => 'O que leem os fundadores';

  @override
  String founderBookCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n livros',
      one: '1 livro',
      zero: '$n livros',
    );
    return '$_temp0';
  }

  @override
  String get founderTheirBooks => 'Os livros que recomendou';

  @override
  String founderRole(String id, String role) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'bill_gates': 'Cofundador da Microsoft',
      'warren_buffett': 'O investidor que construiu a Berkshire Hathaway',
      'mark_zuckerberg': 'Fundador do Facebook',
      'charlie_munger': 'Sócio de Warren Buffett na Berkshire Hathaway',
      'marc_andreessen': 'Cofundador da Netscape e da Andreessen Horowitz',
      'tobi_lutke': 'Fundador da Shopify',
      'naval_ravikant': 'Cofundador da AngelList',
      'other': '$role',
    });
    return '$_temp0';
  }

  @override
  String founderWhere(String id, String where) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'gates_summer': 'GatesNotes, os seus livros para o verão',
      'berkshire_meeting': 'a assembleia anual da Berkshire Hathaway',
      'berkshire_letter': 'a sua carta aos acionistas da Berkshire Hathaway',
      'year_of_books': 'A Year of Books, no Facebook',
      'publisher_praise': 'o seu elogio ao livro, no site da editora',
      'ferriss_five':
          'The Tim Ferriss Show, entre os cinco melhores livros que já leu',
      'other': '$where',
    });
    return '$_temp0';
  }

  @override
  String founderAbout(String name) {
    return 'São livros que $name recomendou em público, com as palavras citadas e o sítio onde as disse. $name não tem qualquer ligação com o Astute.';
  }

  @override
  String founderPhoto(String author, String licence) {
    return 'Foto: $author, $licence, Wikimedia Commons, recortada';
  }

  @override
  String founderAlso(String names) {
    return 'Também recomendado por $names';
  }

  @override
  String get firstCardTitle => 'A tua primeira carta';

  @override
  String get firstCardSwipeOn => 'Desliza para continuar';

  @override
  String get trialOfferTitle => 'Experimenta todo o Astute+.';

  @override
  String get trialOfferMark => 'Astute+.';

  @override
  String get trialOfferLine =>
      'As cinco cartas de hoje esperam por ti de qualquer forma.';

  @override
  String get trialStepToday => 'Hoje';

  @override
  String get trialStepTodayLine => 'Abre-se todo o Astute+. Não pagas nada.';

  @override
  String trialStepDay(int day) {
    return 'Dia $day';
  }

  @override
  String trialStepReminderLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Enviamos-te uma notificação: faltam $days dias.',
      one: 'Enviamos-te uma notificação: falta 1 dia.',
      zero: 'Enviamos-te uma notificação: faltam $days dias.',
    );
    return '$_temp0';
  }

  @override
  String get trialStepChargeLine =>
      'Renova-se todos os anos. Cancela pelo menos 24 horas antes e não pagas nada.';

  @override
  String get trialOfferStart => 'Começar o teste gratuito';

  @override
  String get trialOfferFree => 'Continuar grátis';

  @override
  String get paywallStepFree => 'Tudo grátis';

  @override
  String get paywallStepRemind => 'Avisamos-te';

  @override
  String get paywallChargedToday => 'Cobrado hoje · Cancela quando quiseres';

  @override
  String paywallGoalTitle(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'Para quem quer decidir melhor.',
      'money': 'Para quem não se deixa enganar com dinheiro.',
      'people': 'Para quem quer perceber as pessoas.',
      'news': 'Para quem não se deixa levar pelos títulos.',
      'health': 'Para quem quer provas sobre saúde.',
      'business': 'Para quem quer ver claro no trabalho.',
      'other': 'Para quem quer ver claro.',
    });
    return '$_temp0';
  }

  @override
  String paywallGoalMark(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'melhor.',
      'money': 'dinheiro.',
      'people': 'pessoas.',
      'news': 'títulos.',
      'health': 'saúde.',
      'business': 'trabalho.',
      'other': 'claro.',
    });
    return '$_temp0';
  }

  @override
  String paywallMadeLine(String subjects) {
    return 'Cinco cartas por dia de $subjects, ao teu nível. As que falhas voltam até ficarem. E vês-te mudar, semana a semana.';
  }

  @override
  String subjectsTwo(String a, String b) {
    return '$a e $b';
  }

  @override
  String subjectsThree(String a, String b, String c) {
    return '$a, $b e $c';
  }

  @override
  String get firstWeekTitle => 'A tua primeira semana';

  @override
  String get firstMonthTitle => 'O teu primeiro mês';

  @override
  String firstOfferDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias de leitura',
      one: 'Um dia de leitura',
    );
    return '$_temp0';
  }

  @override
  String get firstWeekBest => 'A melhor carta da semana';

  @override
  String get firstMonthBest => 'A melhor carta do mês';

  @override
  String firstOfferBestWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'said': 'Contaste-a a alguém.',
      'liked': 'Gostaste dela.',
      'saved': 'Guardaste-a.',
      'changed': 'Fez-te mudar de ideias.',
      'right': 'Acertaste.',
      'other': 'Ficaste com ela.',
    });
    return '$_temp0';
  }

  @override
  String firstOfferTrialTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+, grátis durante $days dias',
      one: 'Astute+, grátis durante um dia',
    );
    return '$_temp0';
  }

  @override
  String get firstOfferPlusLine =>
      'Todos os dias, as cinco cartas escolhidas para ti, todos os cursos e livros em 15 minutos.';

  @override
  String get firstOfferNotNow => 'Agora não';

  @override
  String get listenEntry => 'Ouve as cinco de hoje';

  @override
  String get listenEntryShort => 'Ouvir';

  @override
  String get listenTitle => 'As cinco de hoje';

  @override
  String get listenQuestion => 'Pergunta';

  @override
  String get listenThink => 'Pensa nisso…';

  @override
  String get listenAnswer => 'Resposta';

  @override
  String get listenPreparing => 'A preparar a voz…';

  @override
  String get listenWaiting => 'A próxima carta está a chegar…';

  @override
  String get listenFreeNote =>
      'A primeira carta é grátis; as outras, com o Astute+.';

  @override
  String get listenOfferTitle => 'As outras cartas de hoje, lidas para ti';

  @override
  String get listenOfferLine =>
      'Com o Astute+ ouves as cinco todos os dias, mesmo com o ecrã bloqueado.';

  @override
  String get listenNothing => 'Nada para ouvir nesta carta';

  @override
  String get listenCardUnavailable => 'Indisponível de momento';

  @override
  String get listenUnavailable =>
      'Ouvir não está disponível de momento. Tenta mais tarde.';

  @override
  String get listenTomorrow => 'Por hoje, ouvir fica por aqui: amanhã há mais.';

  @override
  String get listenDone => 'Todas as cartas de hoje, ouvidas.';

  @override
  String get listenAgain => 'Ouvir outra vez';

  @override
  String get listenNextCard => 'Carta seguinte';

  @override
  String summaryReadIn(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Lê em $minutes minutos',
      one: 'Lê em 1 minuto',
    );
    return '$_temp0';
  }

  @override
  String get summaryContinue => 'Continuar a ler';

  @override
  String get summaryAgain => 'Ler de novo';

  @override
  String summaryPartOf(int part, int of) {
    return 'Parte $part de $of';
  }

  @override
  String summaryMinutesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'faltam $n min',
      one: 'falta 1 min',
    );
    return '$_temp0';
  }

  @override
  String summaryListenFor(int minutes) {
    return 'Ouvir · $minutes min';
  }

  @override
  String get summaryPause => 'Pausa';

  @override
  String get summaryResume => 'Continuar a ouvir';

  @override
  String get summaryFreeNote =>
      'A primeira parte é grátis; o resto vem com o Astute+.';

  @override
  String get summaryTitle => 'O resumo';

  @override
  String get summaryNowPlaying => 'A tocar';

  @override
  String get summaryNextPart => 'Parte seguinte';

  @override
  String get summaryFinish => 'Terminar';

  @override
  String get summaryContents => 'Índice';

  @override
  String summaryDoneTitle(String title) {
    return 'Leste $title';
  }

  @override
  String get summaryDoneLine => 'As cartas do livro ajudam as ideias a ficar.';

  @override
  String get summaryToCards => 'As ideias em cartas';

  @override
  String get summaryBackToBook => 'Voltar ao livro';

  @override
  String get summaryGateTitle => 'O resto deste resumo vem com o Astute+';

  @override
  String summaryGateLine(int parts) {
    return 'As $parts partes, para ler e ouvir, de cada livro. Os livros da semana são grátis para todos.';
  }

  @override
  String get summaryNeedsNetwork => 'Este resumo precisa de internet uma vez.';

  @override
  String get bookAudioBack => 'Recuar 15 segundos';

  @override
  String get bookAudioWaiting => 'A próxima parte está a caminho…';

  @override
  String get bookAudioDone => 'Ouvido até ao fim.';

  @override
  String get bookAudioOfferTitle => 'Ouve o resto do livro';

  @override
  String get bookAudioOfferLine =>
      'Com o Astute+ cada resumo é lido para ti por inteiro, mesmo com o ecrã bloqueado.';

  @override
  String get bookAudioStop => 'Parar de ouvir';

  @override
  String get bookAudioOpen => 'Abrir o leitor';

  @override
  String get inviteSection => 'Amigos';

  @override
  String get inviteRow => 'Convida um amigo';

  @override
  String get inviteRowLine => 'Uma semana de Astute+ para os dois';

  @override
  String get inviteCodeRow => 'Tens um código?';

  @override
  String get inviteCodeAccepted => 'Código aceite';

  @override
  String get inviteCodeAcceptedLine =>
      'A tua semana começa quando terminares o primeiro dia';

  @override
  String get inviteSheetLine =>
      'Envia o teu código a um amigo. Quando ele terminar o primeiro dia, as cinco cartas, cada um recebe uma semana de Astute+.';

  @override
  String get inviteYourCode => 'O teu código';

  @override
  String get inviteCopy => 'Copiar';

  @override
  String get inviteSend => 'Enviar o convite';

  @override
  String inviteRules(int cap) {
    return 'Vale para uma conta nova que nunca teve Astute+. Recebes até $cap semanas por ano.';
  }

  @override
  String inviteWeeksSoFar(int n, int cap) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n semanas de $cap este ano',
      one: '1 semana de $cap este ano',
    );
    return '$_temp0';
  }

  @override
  String inviteCapped(int cap) {
    return 'Já tiveste as $cap semanas deste ano. Os teus amigos continuam a receber a deles.';
  }

  @override
  String inviteMessage(String code, String link) {
    return 'Convido-te para o Astute: cinco cartas por dia para manter a mente afiada. Com o meu código $code, quando terminares o primeiro dia, cada um de nós recebe uma semana de Astute+.\n$link';
  }

  @override
  String inviteMessageCapped(String code, String link) {
    return 'Convido-te para o Astute: cinco cartas por dia para manter a mente afiada. Com o meu código $code, quando terminares o primeiro dia, recebes uma semana de Astute+ de oferta.\n$link';
  }

  @override
  String get inviteCodeTitle => 'O código de um amigo';

  @override
  String get inviteCodeLine =>
      'Escreve o código que um amigo te enviou. Quando terminares o primeiro dia, cada um recebe uma semana de Astute+.';

  @override
  String get inviteCodeUse => 'Usar o código';

  @override
  String get inviteCodeWaitingLine =>
      'Termina o primeiro dia, as cinco cartas: aí começa a semana de Astute+, para ti e para o amigo que te convidou.';

  @override
  String get inviteRefusedUnknown =>
      'Esse código não existe. Confirma os caracteres e tenta outra vez.';

  @override
  String get inviteRefusedOwn =>
      'Esse é o teu próprio código: envia-o a um amigo.';

  @override
  String get inviteRefusedUsed => 'Já usaste o código de um amigo.';

  @override
  String get inviteRefusedLate =>
      'Os códigos são para contas novas, na primeira semana.';

  @override
  String get inviteRefusedPlus =>
      'Os códigos são para contas que nunca tiveram Astute+.';

  @override
  String get inviteSuccessTitle => 'Uma semana de Astute+, oferecida.';

  @override
  String get inviteSuccessPlan => 'Astute+ · uma semana';

  @override
  String inviteSuccessUntil(String date) {
    return 'Até $date';
  }

  @override
  String get inviteSuccessFoot =>
      'Nada a pagar e nada a cancelar: depois voltas ao plano gratuito.';

  @override
  String inviteEarned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n amigos terminaram o primeiro dia: $n semanas de Astute+ para ti.',
      one: 'Um amigo terminou o primeiro dia: uma semana de Astute+ para ti.',
    );
    return '$_temp0';
  }

  @override
  String get firstDayTitle => 'Terminaste o teu primeiro dia';

  @override
  String firstDayRight(int right, int total) {
    return 'Acertaste $right em $total.';
  }

  @override
  String get firstDayRemind => 'Lembra-me amanhã';

  @override
  String firstDayReminded(String time) {
    return 'Lembramos-te amanhã às $time.';
  }

  @override
  String firstDaySureEven(int sure, int right, int total) {
    return 'Estavas $sure% seguro e acertaste $right em $total: quase na medida certa.';
  }

  @override
  String firstDaySureUnder(int sure, int right, int total) {
    return 'Estavas $sure% seguro e acertaste $right em $total: sabes mais do que pensas.';
  }

  @override
  String firstDaySureOver(int sure, int right, int total) {
    return 'Estavas $sure% seguro e acertaste $right em $total. Daqui a uns dias vês quanto vale o teu «tenho a certeza».';
  }

  @override
  String get firstDayOpensTomorrow => 'amanhã';

  @override
  String get firstDaySeeYou => 'Até amanhã';

  @override
  String get earlyReadingTag => 'Primeira leitura';

  @override
  String earlyReadingAll(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vezes, e acertaste todas',
      two: 'duas vezes, e acertaste as duas',
      one: 'uma vez, e acertaste',
    );
    return 'Até agora: disseste $level% $_temp0.';
  }

  @override
  String earlyReadingNone(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vezes, e falhaste todas',
      two: 'duas vezes, e falhaste as duas',
      one: 'uma vez, e falhaste',
    );
    return 'Até agora: disseste $level% $_temp0.';
  }

  @override
  String earlyReadingSome(int level, int n, int right) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vezes',
      two: 'duas vezes',
    );
    String _temp1 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$right vezes',
      two: 'duas vezes',
      one: 'uma vez',
    );
    return 'Até agora: disseste $level% $_temp0, e acertaste $_temp1.';
  }

  @override
  String get journeyClearEyebrow => 'Esta semana, à vista';

  @override
  String journeyClearBlind(String subject) {
    return 'O teu ponto cego: $subject';
  }

  @override
  String journeyClearStrong(String subject) {
    return 'O teu ponto forte: $subject';
  }

  @override
  String journeyClearShare(String pct, int n) {
    return '$pct certas nas tuas últimas $n respostas desta área.';
  }

  @override
  String journeyClearMemoryDays(int days, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dias',
      two: 'dois dias',
      one: 'um dia',
    );
    return 'Após $_temp0, ainda te lembras de $right de $of.';
  }

  @override
  String journeyClearMemoryWeeks(int weeks, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks semanas',
      one: 'uma semana',
    );
    return 'Após $_temp0, ainda te lembras de $right de $of.';
  }

  @override
  String get journeyClearBlindNotYet =>
      'Seis respostas em duas áreas e aqui aparece a que mais falhas.';

  @override
  String get journeyClearStrongNotYet =>
      'Seis respostas numa área e aqui aparece aquela em que és melhor.';

  @override
  String journeyClearSureNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          'Mais $n respostas a dizer quão certo estás, e aqui aparece uma primeira leitura.',
      one: 'Mais uma resposta a dizer quão certo estás, e aqui aparece uma primeira leitura.',
    );
    return '$_temp0';
  }

  @override
  String get journeyClearMemoryNotYet =>
      'As cartas voltam ao fim de 2, 7 e 21 dias: aqui vês quantas ainda recordas.';

  @override
  String get journeyPreviewDoor =>
      'Todas as semanas um número diferente. O Astute+ abre o resto.';

  @override
  String weekSheetOf(String date) {
    return 'A semana de $date';
  }

  @override
  String weekSheetRightValue(int right, int n) {
    return '$right de $n';
  }

  @override
  String get weekSheetRightLabel => 'Respostas certas';

  @override
  String weekSheetAcross(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'em $n respostas',
      one: 'em 1 resposta',
    );
    return '$_temp0';
  }

  @override
  String get weekSheetOverLabel => 'Onde confias demais';

  @override
  String get weekSheetMemoryLabel => 'O que ainda recordas';

  @override
  String get weekSheetAccount => 'Guarda a tua semana em qualquer telemóvel';

  @override
  String giftTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'O Astute+ é teu durante $days dias.',
      one: 'O Astute+ é teu durante um dia.',
    );
    return '$_temp0';
  }

  @override
  String get giftMark => 'teu';

  @override
  String get giftLine => 'Sem cartão, nada a cancelar.';

  @override
  String get giftStepEndLine => 'Voltas ao plano gratuito. Nada é cobrado.';

  @override
  String get giftStart => 'Começar a ler';

  @override
  String giftEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'O Astute+ é teu por mais $days dias.',
      one: 'Último dia do Astute+.',
    );
    return '$_temp0';
  }

  @override
  String giftPlanUntil(String date) {
    return 'Astute+ · oferecido até $date';
  }

  @override
  String get giftEndEyebrow => 'A tua oferta terminou';

  @override
  String giftEndTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Os teus $days dias com o Astute+.',
      one: 'O teu dia com o Astute+.',
    );
    return '$_temp0';
  }

  @override
  String get giftEndDaysLabel => 'dias lidos';

  @override
  String giftEndBackRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'falhadas, depois certas',
      one: 'falhada, depois certa',
    );
    return '$_temp0';
  }

  @override
  String get giftLossTitle => 'A partir de hoje, no plano gratuito';

  @override
  String giftLossRandom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n das tuas cinco cartas chegam ao acaso.',
      one: 'Uma das tuas cinco cartas chega ao acaso.',
    );
    return '$_temp0';
  }

  @override
  String get giftLossMisses =>
      'As que falhas já não voltam nas tuas cinco: esperam por ti em Explorar.';

  @override
  String get giftLossAsk => 'O assistente em cada carta fica no Astute+.';

  @override
  String get giftKeep => 'Ficar com o Astute+';

  @override
  String sixthRandomToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Hoje, $n das tuas cinco chegaram ao acaso.',
      one: 'Hoje, uma das tuas cinco chegou ao acaso.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTodayPlus =>
      'Com o Astute+, as cinco teriam sido escolhidas para ti.';

  @override
  String sixthRandomTomorrow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Amanhã, $n das tuas cinco vão chegar ao acaso.',
      one: 'Amanhã, uma das tuas cinco vai chegar ao acaso.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTomorrowPlus =>
      'Com o Astute+, as cinco escolhidas para ti: da tua mistura, ao teu nível.';

  @override
  String sixthSureWrong(String sure) {
    return 'Hoje falhaste uma de que estavas $sure seguro.';
  }

  @override
  String get sixthSureWrongPlus => 'Com o Astute+, volta nas tuas cinco.';

  @override
  String sixthMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Voltaram $n cartas que falhaste: esperam por ti em Explorar.',
      one: 'Voltou uma carta que falhaste: espera por ti em Explorar.',
    );
    return '$_temp0';
  }

  @override
  String get sixthMissesPlus =>
      'Com o Astute+, as que falhas voltam nas tuas cinco, uma por dia.';

  @override
  String sixthLevel(String subject, int right, int of) {
    return 'Em $subject, acertas $right em $of.';
  }

  @override
  String sixthLevelPlus(String subject) {
    return 'Com o Astute+, as tuas cartas de $subject subiriam de nível.';
  }

  @override
  String get paywallScience =>
      'A calibração mede-se e treina-se com feedback. O Astute mede a tua.';

  @override
  String get paywallScienceSource =>
      'Investigação sobre previsão: Tetlock, Mellers';

  @override
  String get paywallWarnBefore => 'Avisamos-te dois dias antes da cobrança';

  @override
  String get plusInTheAppAndroid =>
      'O Astute+ está na app: descarrega o Astute no Android para começar o teste gratuito. Em breve no iPhone.';

  @override
  String get exploreCapTitle => 'Por hoje, Explorar acaba aqui.';

  @override
  String exploreCapLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Leste $n cartas além das tuas cinco. Amanhã há mais.',
      one: 'Leste uma carta além das tuas cinco. Amanhã há mais.',
    );
    return '$_temp0';
  }

  @override
  String get exploreCapPlus => 'Com o Astute+, Explorar não tem fim.';

  @override
  String todayLineSure(int right, int asked, int sure) {
    return 'Ontem $right em $asked, e estavas $sure% seguro.';
  }

  @override
  String todayLineRight(int right, int asked) {
    return 'Ontem $right em $asked.';
  }

  @override
  String get todayLineRead => 'Ontem leste as cinco.';

  @override
  String todayLineFirstSubject(String subject) {
    return 'Hoje, a tua primeira carta de $subject.';
  }

  @override
  String freezeSavedLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Saltaste $days dias: a tua sequência está salva.',
      one: 'Ontem saltaste o dia: a tua sequência está salva.',
    );
    return '$_temp0';
  }

  @override
  String freezeCoversLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Se saltares um dia, a sequência aguenta: tens $n proteções.',
      one: 'Se saltares um dia, a sequência aguenta: tens 1 proteção.',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentEyebrow => 'Seguidos';

  @override
  String streakMomentUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'dias',
      one: 'dia',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentWeek =>
      'Uma semana inteira. Amanhã, mais uma das cinco cartas é escolhida para ti.';

  @override
  String streakMomentNext(int next) {
    return 'Amanhã serão $next.';
  }

  @override
  String get deeperWatchMore => 'Ver o vídeo';

  @override
  String get introTopicsTitle => 'Vinte temas';

  @override
  String get introMixTitle => 'Tu escolhes a mistura';

  @override
  String get introMixLine =>
      'Baixa um tema para ver menos, ou desliga-o de vez.';

  @override
  String get introThirtyTitle => 'Dois minutos por dia';

  @override
  String get introThirtyLine =>
      'Uma notificação, cinco cartas e uma sequência que não vais querer quebrar.';

  @override
  String introNotifyWhen(String time) {
    return 'Amanhã, $time';
  }

  @override
  String get introNotifyLine => 'As tuas cinco estão prontas.';

  @override
  String get introOneOfFive => '1 DE 5';

  @override
  String get introDayOne => 'DIA 2';

  @override
  String get introTapTomorrow => 'TOCA AMANHÃ PARA DESCOBRIR';

  @override
  String get introDayOneTomorrow => 'DIA 1 · HOJE';

  @override
  String get introDaySevenStreak => 'DIA 7 · PRIMEIRA SEQUÊNCIA';

  @override
  String get introRainLine => 'Todas as manhãs cinco novas, tiradas dos vinte.';

  @override
  String get gameStepSixty1 => 'Oito afirmações, um minuto';

  @override
  String get gameStepSixty2 => 'Toca em Verdadeiro ou Falso, rápido';

  @override
  String get gameStepSixty3 => 'Mantém a sequência';

  @override
  String get gameStepBigger1 => 'Duas cartas, dois números';

  @override
  String get gameStepBigger2 => 'Toca na maior';

  @override
  String get gameStepBigger3 => 'Descobre os números reais';

  @override
  String get gameStepRange1 => 'Adivinha o número';

  @override
  String get gameStepRange2 => 'Escolhe a largura do intervalo';

  @override
  String get gameStepRange3 => 'Estreito e certo vale mais';

  @override
  String get gameStepOrder1 => 'Quatro momentos da história';

  @override
  String get gameStepOrder2 => 'Põe-nos por ordem';

  @override
  String get gameStepOrder3 => 'Vê os anos revelados';

  @override
  String get gameVerdictTop => 'Impecável!';

  @override
  String get gameVerdictGood => 'Excelente!';

  @override
  String get gameVerdictOk => 'Bom trabalho';

  @override
  String get gameVerdictLow => 'Continua';

  @override
  String get gameNoBest => 'A tua primeira ronda';

  @override
  String get personalWhyTitle => 'Porque queres aprender?';

  @override
  String get personalWhyLine => 'Escolhe a que mais se parece contigo.';

  @override
  String get personalWhyWork => 'Pelo trabalho';

  @override
  String get personalWhyWorkLine => 'Mais afiado no que faço';

  @override
  String get personalWhyCuriosity => 'Por curiosidade';

  @override
  String get personalWhyCuriosityLine =>
      'Gosto de saber como as coisas funcionam';

  @override
  String get personalWhyImpress => 'Para impressionar';

  @override
  String get personalWhyImpressLine => 'Algo bom para contar ao jantar';

  @override
  String get personalTimeTitle => 'Quanto tempo por dia?';

  @override
  String get personalTimeLine =>
      'Pouco e sempre vale mais que muito e raramente.';

  @override
  String personalMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get personalTime2Line => 'O tempo de um café';

  @override
  String get personalTime5Line => 'Cinco cartas, sem pressa';

  @override
  String get personalTime10Line => 'Cinco cartas e o porquê por trás';

  @override
  String get personalWhenTitle => 'Quando costumas ler?';

  @override
  String get personalWhenLine =>
      'Avisamos-te a essa hora. Podes mudá-la quando quiseres.';

  @override
  String get personalWhenMorning => 'De manhã';

  @override
  String get personalWhenLunch => 'Numa pausa';

  @override
  String get personalWhenEvening => 'À noite';

  @override
  String get personalGoalTitle => 'Define um objetivo';

  @override
  String personalGoalLine(int minutes) {
    return '$minutes minutos por dia. Quantos dias seguidos?';
  }

  @override
  String get personalGoalUnit => 'dias seguidos';

  @override
  String get personalGoalPopular => 'Recomendado';

  @override
  String personalGoalCommit(int days) {
    return 'Vou fazer $days dias';
  }

  @override
  String get personalGoalMeaning3 => 'Um primeiro gosto';

  @override
  String get personalGoalMeaning3Line =>
      'O suficiente para veres se é para ti.';

  @override
  String get personalGoalMeaning7 => 'Uma semana inteira';

  @override
  String get personalGoalMeaning7Line => 'Sete dias, trinta e cinco cartas.';

  @override
  String get personalGoalMeaning14 => 'Duas semanas inteiras';

  @override
  String get personalGoalMeaning14Line => 'Catorze dias, setenta cartas.';

  @override
  String get personalGoalMeaning30 => 'Um mês inteiro';

  @override
  String get personalGoalMeaning30Line =>
      'Trinta dias, cento e cinquenta cartas.';

  @override
  String personalGoalCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count coisas novas que vais saber',
      one: '1 coisa nova que vais saber',
    );
    return '$_temp0';
  }

  @override
  String get paywallWhyWorkTitle => 'No trabalho,\nninguém te engana.';

  @override
  String get paywallWhyWorkMark => 'engana.';

  @override
  String get paywallWhyCuriousTitle => 'Curiosidade sim,\nenganos não.';

  @override
  String get paywallWhyCuriousMark => 'Curiosidade sim,';

  @override
  String get paywallWhyImpressTitle => 'A melhor história.\nE é verdade.';

  @override
  String get paywallWhyImpressMark => 'verdade.';

  @override
  String streakGoalKept(int goal) {
    return '$goal seguidos: objetivo cumprido.';
  }

  @override
  String streakGoalToGo(int goal, int left) {
    return 'O teu objetivo: $goal seguidos. Faltam $left.';
  }

  @override
  String get moreLikeThis => 'Mais assim';

  @override
  String moreOfSubject(String subject) {
    return 'Mais $subject';
  }

  @override
  String lessOfSubject(String subject) {
    return 'Menos $subject';
  }

  @override
  String get notifPreTitle => 'As tuas cinco, à hora certa';

  @override
  String get notifPreLine =>
      'Uma só notificação por dia com a pergunta à tua espera. Podes mudar a hora no Perfil.';

  @override
  String get notifPreYes => 'Ativar';

  @override
  String get notifPreNotNow => 'Agora não';

  @override
  String placePillNear(String place) {
    return 'Perto de $place';
  }

  @override
  String placePillIn(String place) {
    return 'Em $place';
  }

  @override
  String get newsAllOfToday => 'Tudo de hoje';

  @override
  String get newsTodaysNews => 'As notícias de hoje';

  @override
  String get newsOverview => 'Visão geral';

  @override
  String get newsExplainSimply => 'Explicado de forma simples';

  @override
  String get newsTwoSides => 'Dois lados';

  @override
  String get newsHowWeGotHere => 'Como chegámos aqui';

  @override
  String get newsListen => 'Ouvir';

  @override
  String get newsListenAll => 'Ouvir tudo';

  @override
  String newsMinutes(int n) {
    return '$n min';
  }

  @override
  String newsDeskToday(String desk) {
    return '$desk hoje';
  }

  @override
  String newsStories(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n notícias',
      one: '1 notícia',
    );
    return '$_temp0';
  }

  @override
  String get newsSeeAll => 'Ver tudo';

  @override
  String get newsLead => 'Destaque';

  @override
  String get newsMoreLikeThis => 'Mais notícias como esta?';

  @override
  String get newsSourcesChecked => 'Cada facto verificado com elas';

  @override
  String get profileTipTitle => 'À tua maneira';

  @override
  String get profileTipLine =>
      'No Perfil podes mudar os teus temas, escolher as competências que queres desenvolver e mudar o teu lembrete.';

  @override
  String get profileTipOpen => 'Abrir Perfil';

  @override
  String get profileTipLater => 'Depois';

  @override
  String get profileTipEyebrow => 'No perfil';

  @override
  String get notifPreNow => 'agora';

  @override
  String get profileTipShort =>
      'Tudo isto, podes mudar quando quiseres no Perfil.';

  @override
  String get profileTipSubjects => 'Temas';

  @override
  String get profileTipSkills => 'Competências';

  @override
  String get profileTipReminder => 'Lembrete';

  @override
  String get profileGuideTitle => 'É aqui que ajustas o Astute';

  @override
  String get profileGuideLine =>
      'Temas e competências aqui em baixo. O lembrete, na roda dentada.';

  @override
  String get profileGuideClose => 'Fechar';

  @override
  String get learnTitle => 'Aprende';

  @override
  String get learnLine =>
      'De dez minutos a uma hora: escolhe conforme o tempo que tens.';

  @override
  String get learnMiniTitle => 'Cursos';

  @override
  String get learnMiniLine =>
      'Um tema em dez cartas, da mais fácil à mais difícil.';

  @override
  String get learnMiniDuration => '10 cartas · ~10 min';

  @override
  String learnLevel(int n) {
    return 'Nível $n';
  }

  @override
  String get learnCoursesTitle => 'Cursos';

  @override
  String get learnCoursesLine => 'Lições longas para ler, ouvir e ver.';

  @override
  String learnCourseDuration(int n, int minutes) {
    return '$n lições · $minutes min';
  }

  @override
  String get learnBooksTitle => 'Livros';

  @override
  String get learnBooksLine => 'Um livro inteiro em cerca de 15 minutos.';

  @override
  String get learnBookDuration => '~15 min · lê ou ouve';

  @override
  String get learnContinueCourse => 'Continuar com o curso';

  @override
  String get learnSeeAll => 'Ver tudo';

  @override
  String get learnMiniKicker => 'Curso';

  @override
  String get learnCourseKicker => 'Um curso sobre este tema';

  @override
  String coverMiniLabel(int n) {
    return 'Curso · $n cartas';
  }

  @override
  String get coverCourseLabel => 'Curso';

  @override
  String signingInWithMethod(String method) {
    return 'A entrar com $method…';
  }

  @override
  String get signInVeilDone => 'Pronto, já entraste';

  @override
  String get signInVeilLine => 'A guardar os teus dias';

  @override
  String get tfWhy => 'Porquê';

  @override
  String get tfRightShort => 'Certo.';

  @override
  String tfWrongShort(String side) {
    return 'É $side.';
  }

  @override
  String get fiveIntroHead => 'Cinco perguntas. Cinco temas. Uma pontuação.';

  @override
  String get fiveIntroLine =>
      'As mesmas cinco para todos hoje. Responde, confirma e vê onde ficas.';

  @override
  String get fiveIntroMinutes => 'Cerca de 2 min';

  @override
  String fiveIntroPoints(int max) {
    return '$max pontos';
  }

  @override
  String fiveIntroPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n jogadores até agora',
      one: '1 jogador até agora',
    );
    return '$_temp0';
  }

  @override
  String fiveIntroStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias seguidos',
      one: '1 dia seguido',
    );
    return '$_temp0';
  }

  @override
  String get fiveStart => 'Jogar';

  @override
  String fiveResume(int n, int total) {
    return 'Continuar · $n de $total';
  }

  @override
  String fiveVerdict(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      '0': 'Cinco difíceis hoje.',
      '1': 'Uma certa. Amanhã, mais cinco.',
      '2': 'Duas certas. Nada mal.',
      '3': 'Três certas. Sólido.',
      '4': 'Quatro certas. Afiado.',
      '5': 'Todas as cinco. Impecável.',
      'other': '$right certas.',
    });
    return '$_temp0';
  }

  @override
  String get fiveReview => 'Rever';

  @override
  String get fiveScore => 'Pontuação';

  @override
  String paywallFreeFirst(int n) {
    return 'Primeiras $n';
  }

  @override
  String get xwTitle => 'As palavras cruzadas do dia';

  @override
  String get xwTile => 'Palavras cruzadas';

  @override
  String get xwSkill => 'Memória';

  @override
  String get xwAsks => 'As notícias de hoje, numa grelha pequena.';

  @override
  String get xwRules =>
      'Umas pequenas palavras cruzadas feitas todas as manhãs com as notícias do dia: cada resposta é uma palavra de uma das histórias e cada pista, uma frase da própria história. Medem quanto do que lês fica contigo.';

  @override
  String get xwHow =>
      'As respostas têm de quatro a oito letras, sem espaços nem acentos.';

  @override
  String get xwMadeFrom => 'Feitas com';

  @override
  String get xwEvergreen =>
      'Hoje há poucas notícias, por isso a grelha é feita de coisas que continuam verdadeiras.';

  @override
  String xwWordCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count palavras',
      one: '1 palavra',
    );
    return '$_temp0';
  }

  @override
  String xwStoryCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count histórias',
      one: '1 história',
    );
    return '$_temp0';
  }

  @override
  String get xwAcross => 'Horizontais';

  @override
  String get xwDown => 'Verticais';

  @override
  String xwClueHead(int number, String direction) {
    return '$number $direction';
  }

  @override
  String get xwClues => 'Pistas';

  @override
  String get xwReveal => 'Revelar';

  @override
  String get xwRevealHint => 'Revelar uma letra, uma palavra ou a grelha';

  @override
  String get xwDelete => 'Apagar';

  @override
  String get xwPrev => 'Pista anterior';

  @override
  String get xwNext => 'Pista seguinte';

  @override
  String get xwCheck => 'Verificar';

  @override
  String get xwCheckHint => 'Verificar uma letra, uma palavra ou a grelha';

  @override
  String get xwCheckLine =>
      'As letras erradas são marcadas. As respostas continuam escondidas.';

  @override
  String get xwRevealLine => 'Cada letra revelada é contada.';

  @override
  String get xwThisLetter => 'Esta letra';

  @override
  String get xwThisWord => 'Esta palavra';

  @override
  String get xwWholeGrid => 'A grelha inteira';

  @override
  String xwOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quase: $count letras estão erradas.',
      one: 'Quase: 1 letra está errada.',
    );
    return '$_temp0';
  }

  @override
  String xwCheckOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count letras estão erradas.',
      one: '1 letra está errada.',
    );
    return '$_temp0';
  }

  @override
  String get xwCheckFine => 'Tudo certo até agora.';

  @override
  String get xwCheckEmpty => 'Ainda não há nada para verificar.';

  @override
  String xwChecked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count letras erradas foram apontadas.',
      one: '1 letra errada foi apontada.',
    );
    return '$_temp0';
  }

  @override
  String get xwMarked => 'marcada como errada';

  @override
  String xwSolved(String time) {
    return 'Resolvidas em $time';
  }

  @override
  String get xwClean => 'Todas as casas são tuas.';

  @override
  String get xwFromNews => 'Cada palavra estava nas notícias de hoje.';

  @override
  String xwHelped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Resolvidas, com $count letras reveladas.',
      one: 'Resolvidas, com 1 letra revelada.',
    );
    return '$_temp0';
  }

  @override
  String get xwTime => 'Tempo';

  @override
  String get xwShown => 'Letras reveladas';

  @override
  String get xwWords => 'Palavras';

  @override
  String get xwStories => 'As histórias que contém';

  @override
  String xwSquare(int row, int column, String letter) {
    return 'Linha $row, coluna $column, $letter';
  }

  @override
  String get xwEmpty => 'vazia';

  @override
  String get newsWeek => 'Esta semana';

  @override
  String get newsWeekTitle => 'A semana em notícias';

  @override
  String newsWeekInMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A tua semana em $n minutos',
      one: 'A tua semana num minuto',
    );
    return '$_temp0';
  }

  @override
  String newsWeekCount(int stories, int themes) {
    String _temp0 = intl.Intl.pluralLogic(
      stories,
      locale: localeName,
      other: '$stories notícias',
      one: '1 notícia',
    );
    String _temp1 = intl.Intl.pluralLogic(
      themes,
      locale: localeName,
      other: '$themes temas',
      one: '1 tema',
    );
    return '$_temp0 em $_temp1';
  }

  @override
  String newsWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n dias de notícias até agora',
      one: '1 dia de notícias até agora',
    );
    return '$_temp0';
  }

  @override
  String get newsWeekListen => 'Ouvir o resumo';

  @override
  String get newsWeekIntro => 'A tua semana nas notícias.';

  @override
  String get newsWeekOutro =>
      'Foi esta a tua semana. Todas as notícias estão na app, sempre que quiseres saber mais.';

  @override
  String get newsWeekEmptyTitle => 'A tua semana ainda se está a escrever';

  @override
  String get newsWeekEmptyBody =>
      'Cada edição da manhã acrescenta-lhe algo. Volta dentro de um ou dois dias para a semana inteira, contada em poucos minutos.';

  @override
  String get newsWeekTop => 'As principais notícias';

  @override
  String get newsWeekOpen => 'Ler o resumo';

  @override
  String storyCardKind(int n) {
    return 'História · $n cenas';
  }

  @override
  String get storyCardPlay => 'Toca para ver';

  @override
  String get todayCoverFull => 'Ecrã inteiro';

  @override
  String get todayCoverStory => 'História';

  @override
  String get todayCoverStart => 'Começar';

  @override
  String get todayCoverPlay => 'Reproduzir';

  @override
  String get todayCoverHint => 'Abre em ecrã inteiro';

  @override
  String get todayFullContinue => 'Continuar';

  @override
  String get playerPlaying => 'A TOCAR';

  @override
  String get playerPreparing => 'A PREPARAR';

  @override
  String get playerPaused => 'EM PAUSA';

  @override
  String get playerContinueListening => 'CONTINUAR A OUVIR';

  @override
  String get playerPlayingFromQueue => 'DA TUA FILA';

  @override
  String get playerPlayingFromCourse => 'DO CURSO';

  @override
  String get playerSpeed => 'Velocidade';

  @override
  String get playerSleep => 'Dormir';

  @override
  String get sharpenCheckEyebrow => 'Aplica';

  @override
  String get sharpenCheckRight => 'Certo';

  @override
  String get sharpenCheckNotQuite => 'Não é bem isso';

  @override
  String get sharpenExerciseEyebrow => 'Esta semana';

  @override
  String get sharpenExerciseTake => 'Vou fazer';

  @override
  String get sharpenExerciseTaken => 'Na tua lista desta semana';

  @override
  String get sharpenExerciseDone => 'Marcar como feito';

  @override
  String get sharpenExerciseDoneSaid => 'Feito. Bem cumprido.';

  @override
  String get sharpenTakeawayTitle => 'O que levas contigo';

  @override
  String get sharpenTakeawayLine =>
      'Escolhe uma frase ou escreve a tua. Fica no teu perfil.';

  @override
  String get sharpenTakeawayHint => 'Por palavras tuas';

  @override
  String get sharpenTakeawayKeep => 'Guardar';

  @override
  String get sharpenTakeawayKept => 'Guardado no teu perfil';

  @override
  String sharpenReviewEyebrow(String title) {
    return 'De volta a $title';
  }

  @override
  String get sharpenTakeawaysProfile => 'O que levaste contigo';

  @override
  String paywallTrustLine(String date) {
    return 'Cancela antes de $date e não pagas nada';
  }

  @override
  String get paywallRemindNote => 'Avisamos-te 2 dias antes do fim do teste';

  @override
  String get paywallGetTitle => 'O que recebes';

  @override
  String get paywallFaqTitle => 'Perguntas';

  @override
  String get paywallFaqIncludeQ => 'O que o Astute+ inclui?';

  @override
  String get paywallFaqIncludeA =>
      'As cinco cartas escolhidas para ti. Um assistente de IA que as explica em português. Todos os cursos. Os livros em 15 minutos cada, para ler ou ouvir. Uma nota por semana sobre onde erras. As cartas, por agora, estão em inglês.';

  @override
  String get paywallFaqRefundQ => 'Posso pedir reembolso?';

  @override
  String get paywallFaqRefundA =>
      'No iPhone decide a Apple: pede lá. No Android, pede à Google ou escreve-nos.';

  @override
  String get paywallFaqForgetQ => 'E se me esquecer de cancelar?';

  @override
  String get paywallFaqForgetA =>
      'Se o teu telemóvel permitir notificações do Astute, avisamos-te dois dias antes do fim do teste grátis. Se mesmo assim te cobrarem, podes pedir o reembolso à Apple ou à Google.';

  @override
  String get paywallFaqCancelQ => 'Como cancelo?';

  @override
  String get paywallFaqCancelA =>
      'Quando quiseres, nas subscrições da tua loja: no iPhone em Definições, no teu nome, depois Subscrições; no Android na Play Store, em Pagamentos e subscrições. Ou na app: Perfil → Definições → Gerir subscrição.';

  @override
  String get paywallFaqBeginnerQ => 'É para principiantes?';

  @override
  String get paywallFaqBeginnerA =>
      'Sim. As cartas começam no teu nível e acompanham as tuas respostas, e cada carta explica-se sozinha. Não precisas de saber nada antes.';

  @override
  String get paywallFaqMissQ => 'E se eu perder um dia?';

  @override
  String get paywallFaqMissA =>
      'Não se perde nada. Os dias lidos ficam lá para os reabrires, e as cartas de amanhã estão à tua espera. Não há nada para pôr em dia.';

  @override
  String get paywallReviewsTitle => 'O que os leitores dizem';

  @override
  String get paywallReviewSource => 'Google Play';

  @override
  String paywallReviewTranslated(String language) {
    return 'Traduzida de: $language';
  }

  @override
  String get paywallLangItalian => 'italiano';

  @override
  String get paywallTlToday => 'Hoje';

  @override
  String get paywallTlTodayLine => 'Acesso total: cada carta, curso e livro';

  @override
  String get paywallTlRemindLine => 'Avisamos-te';

  @override
  String get paywallTlAlmostLine => 'O teu teste está quase a acabar';

  @override
  String get paywallTlStartLine =>
      'Começa o teu plano, se não cancelaste pelo menos 24 horas antes';

  @override
  String paywallHeroTitle(String month) {
    return 'Mais afiado até $month';
  }

  @override
  String paywallHeroPlan(String subjects) {
    return 'O teu plano: $subjects · 5 cartas por dia';
  }

  @override
  String get paywallHeroPlanPlain =>
      'O teu plano: 5 cartas por dia, ao teu nível';

  @override
  String paywallFinishBy(String date) {
    return 'Conclui o teu caminho até $date';
  }

  @override
  String get paywallBilledMonthly => 'cobrado todos os meses';

  @override
  String paywallCancelBefore(String date) {
    return 'Cancela 24 horas antes de $date e não pagas';
  }

  @override
  String paywallTryFor(String price) {
    return 'Experimenta por $price';
  }

  @override
  String get paywallContinue => 'Continuar';

  @override
  String get paywallTrialHowTitle => 'Como funciona o teu teste grátis';

  @override
  String get paywallCompareTitle => 'Grátis vs. Astute+';

  @override
  String get paywallCompareFree => 'Grátis';

  @override
  String get paywallCompareDaily => 'Cinco cartas por dia';

  @override
  String get paywallCompareWeekly => 'Os livros da semana';

  @override
  String get libraryTitle => 'Biblioteca';

  @override
  String libraryBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n livros',
      one: '1 livro',
    );
    return '$_temp0';
  }

  @override
  String get libraryMyList => 'Guardados';

  @override
  String get libraryStarted => 'Começados';

  @override
  String get libraryFinished => 'Terminados';

  @override
  String get libraryEmptyMyList =>
      'Guarda um livro na página dele para o leres depois.';

  @override
  String get libraryEmptyStarted => 'Os livros que começares aparecem aqui.';

  @override
  String get libraryEmptyFinished =>
      'Os livros lidos até ao fim aparecem aqui.';

  @override
  String get libraryBrowseBooks => 'Ver os livros';

  @override
  String libraryProfileValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n livros na tua lista',
      one: '1 livro na tua lista',
      zero: 'Os teus livros e cartas',
    );
    return '$_temp0';
  }

  @override
  String get bookAddToList => 'Guardar na minha lista';

  @override
  String get bookRemoveFromList => 'Tirar da minha lista';

  @override
  String get bookAddedToList => 'Guardado na tua lista';

  @override
  String get bookRemovedFromList => 'Tirado da tua lista';

  @override
  String sjKicker(String subject) {
    return 'A tua viagem em $subject';
  }

  @override
  String sjIdeasIn(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ideias aprendidas em $subject',
      one: 'ideia aprendida em $subject',
    );
    return '$_temp0';
  }

  @override
  String get sjRight => 'Acertos';

  @override
  String get sjThisWeek => 'Esta semana';

  @override
  String get sjToReview => 'Para rever';

  @override
  String get sjWeeks => 'As tuas últimas oito semanas';

  @override
  String get sjWeeksLine => 'Ideias aprendidas por semana';

  @override
  String sjWeeksEmpty(String subject) {
    return 'Lê algumas cartas de $subject e as tuas semanas aparecem aqui.';
  }

  @override
  String sjLessons(int done, int total) {
    return '$done de $total lições';
  }

  @override
  String get sjContinue => 'Continuar';

  @override
  String get sjFinished => 'Concluído';

  @override
  String sjReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ideias para rever',
      one: 'Uma ideia para rever',
    );
    return '$_temp0';
  }

  @override
  String get sjReviewLine => 'Responde outra vez antes que se apaguem.';

  @override
  String sjLockedTitle(String subject) {
    return 'Vê toda a tua viagem em $subject';
  }

  @override
  String sjLockedLine(String subject) {
    return 'Cada passo do caminho, a tua precisão, as tuas semanas e o que rever antes que se apague. Tudo em $subject.';
  }

  @override
  String get sjUnlock => 'Desbloquear com Astute+';

  @override
  String coursesIndexLine(int subjects, int courses) {
    return '$subjects temas · $courses cursos';
  }

  @override
  String coursesSubjectLine(int courses, int lessons) {
    String _temp0 = intl.Intl.pluralLogic(
      courses,
      locale: localeName,
      other: '$courses cursos',
      one: 'Um curso',
    );
    return '$_temp0 · $lessons lições';
  }

  @override
  String get voiceLimitEyebrow => 'Ouvir';

  @override
  String get voiceLimitFreeTitle => 'Acabou a escuta grátis de hoje';

  @override
  String get voiceLimitFreeBody =>
      'No plano grátis ouves algumas notícias e lições por dia. Com o Astute+ continuas a ouvir.';

  @override
  String get voiceLimitFreeAction => 'Continuar a ouvir com Astute+';

  @override
  String get voiceLimitNotNow => 'Agora não';

  @override
  String get voiceLimitPlusTitle => 'Hoje já ouviste muito';

  @override
  String voiceLimitPlusBody(String when) {
    return 'Ouvir volta $when. Entretanto, podes ler tudo.';
  }

  @override
  String voiceLimitAtTime(String time) {
    return 'às $time';
  }

  @override
  String voiceLimitTomorrowAt(String time) {
    return 'amanhã às $time';
  }

  @override
  String get voiceLimitOk => 'Percebi';

  @override
  String get voiceUnavailableTitle => 'Ouvir não está disponível de momento';

  @override
  String get voiceUnavailableBody =>
      'Tenta de novo daqui a pouco. Entretanto, cada notícia e lição está aqui para ler.';

  @override
  String get voiceOfflineTitle => 'Não foi possível ligar ao Astute';

  @override
  String get voiceOfflineBody =>
      'Verifica a ligação e toca de novo em reproduzir.';

  @override
  String get voiceTomorrowTitle => 'Ouvir volta amanhã';

  @override
  String get voiceTomorrowBody =>
      'Esta ligação já ouviu muito hoje. Entretanto, cada notícia e lição está aqui para ler.';

  @override
  String get coursesEmptyTitle => 'Os cursos estão a caminho';

  @override
  String get coursesEmptyLine =>
      'Estamos a escrever cursos longos, para ler e ouvir. Os cursos e os livros já cá estão.';

  @override
  String get lessonSources => 'Fontes';

  @override
  String get lessonKindRead => 'Ler';

  @override
  String get lessonKindListen => 'Ouvir';

  @override
  String get lessonKindWatch => 'Ver';

  @override
  String coursesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cursos',
      one: '1 curso',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lições',
      one: '1 lição',
    );
    return '$_temp0';
  }

  @override
  String partsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n partes',
      one: '1 parte',
    );
    return '$_temp0';
  }

  @override
  String lessonsDoneOf(int done, int total) {
    return '$done de $total lições feitas';
  }

  @override
  String doneOf(int done, int total) {
    return '$done de $total feitas';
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
  String get courseStart => 'Começar o curso';

  @override
  String get courseStartAgain => 'Recomeçar';

  @override
  String courseContinueLesson(int n) {
    return 'Continuar · Lição $n';
  }

  @override
  String get courseListenRest => 'Ouvir o resto';

  @override
  String get courseListenAll => 'Ouvir o curso';

  @override
  String coursePart(int n) {
    return 'Parte $n';
  }

  @override
  String lessonNumberA11y(String title, int n) {
    return '$title, lição $n';
  }

  @override
  String get lessonDoneA11y => 'feita';

  @override
  String get lessonLockedA11y => 'bloqueada';

  @override
  String get lessonLockedFirst => 'Termina primeiro a lição anterior.';

  @override
  String lessonOfTotal(int n, int total) {
    return 'Lição $n de $total';
  }

  @override
  String get lessonFinishCourse => 'Terminar o curso';

  @override
  String get lessonDoneNext => 'Feito, próxima';

  @override
  String get lessonListen => 'Ouvir esta lição';

  @override
  String get audioForward15 => 'Avançar 15 segundos';

  @override
  String get renewCancelIos =>
      'Renova-se sozinha. Cancela quando quiseres nas Definições.';

  @override
  String get renewCancelAndroid =>
      'Renova-se sozinha. Cancela quando quiseres no Google Play.';

  @override
  String learnForShelf(String skill) {
    return 'Para aprender: $skill';
  }

  @override
  String get learnForLine => 'Cartas para o que queres aprender.';

  @override
  String get libraryForYou => 'Para ti';

  @override
  String get threePicked => 'Escolhidas para ti hoje. Cerca de um minuto.';

  @override
  String get slotTitle => 'A escolha de hoje';

  @override
  String get slotSame => 'O mesmo para todos hoje.';

  @override
  String get slotPicked => 'Escolhidas para ti hoje.';

  @override
  String get slotOpen => 'Abrir';

  @override
  String get slotWatch => 'Ver';

  @override
  String slotHead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n perguntas. Uma pontuação.',
      one: 'Uma pergunta. Uma pontuação.',
    );
    return '$_temp0';
  }

  @override
  String get messageHide => 'Ocultar esta mensagem';

  @override
  String get messageOpen => 'Abrir';

  @override
  String get messageNotNow => 'Agora não';

  @override
  String get playerBack15 => 'Voltar 15 segundos';

  @override
  String get playerForward15 => 'Avançar 15 segundos';

  @override
  String get archiveSearchEvery => 'Pesquisar em todas as cartas';

  @override
  String get crowdTitle => 'Como responderam os leitores';

  @override
  String get crowdTodayTitle => 'Como responderam os jogadores de hoje';

  @override
  String get crowdSidesTitle => 'O que os outros dizem';

  @override
  String crowdRight(int pct) {
    return '$pct% acertaram';
  }

  @override
  String crowdAnswers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count respostas',
      one: '1 resposta',
    );
    return '$_temp0';
  }

  @override
  String crowdPlayers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count jogadores hoje',
      one: '1 jogador hoje',
    );
    return '$_temp0';
  }

  @override
  String crowdFewSoFar(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Até agora responderam $count leitores.',
      one: 'Até agora respondeu 1 leitor.',
    );
    return '$_temp0';
  }

  @override
  String crowdPct(int pct) {
    return '$pct%';
  }

  @override
  String get crowdYou => 'Tu';

  @override
  String get crowdRightAnswer => 'Resposta certa';

  @override
  String get crowdAnswerMark => 'Resposta';

  @override
  String crowdMedian(String value) {
    return 'Palpite mediano: $value';
  }

  @override
  String crowdAverage(String value) {
    return 'Palpite médio: $value';
  }

  @override
  String crowdSameSide(int pct) {
    return '$pct% ficaram do teu lado';
  }

  @override
  String get crowdTooLow => 'Baixo demais';

  @override
  String get crowdTooHigh => 'Alto demais';

  @override
  String subjLevelNode(int n) {
    return 'Nível $n';
  }

  @override
  String subjLevelToNext(int n, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pontos',
      one: '1 ponto',
      zero: '$n pontos',
    );
    return '$_temp0 para o nível $next';
  }

  @override
  String subjLevelRead(String subject) {
    return 'Ler $subject';
  }

  @override
  String get subjLevelDone => 'Feito';

  @override
  String subjLevelUpLine(String subject, int n) {
    return '$subject, nível $n';
  }

  @override
  String subjLevelUpTitle(String tier) {
    return 'O teu novo título: $tier.';
  }

  @override
  String get subjLevelUpGo => 'Continuar';

  @override
  String get subjTier1 => 'Curioso';

  @override
  String get subjTier2 => 'Entusiasta';

  @override
  String get subjTier3 => 'Especialista';

  @override
  String get subjTier4 => 'Erudito';

  @override
  String get subjTier5 => 'Mestre';

  @override
  String cardLevelChip(int n) {
    return 'NÍV. $n';
  }

  @override
  String dayEndKicker(String day, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas',
      one: '1 carta',
      zero: '$n cartas',
    );
    return '$day · $_temp0';
  }

  @override
  String dayEndAll(String w, int n) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'three': 'Leste as três.',
      'four': 'Leste as quatro.',
      'five': 'Leste as cinco.',
      'six': 'Leste as seis.',
      'other': 'Leste as $n.',
    });
    return '$_temp0';
  }

  @override
  String dayEndSome(int read, int n) {
    return '$read de $n cartas lidas.';
  }

  @override
  String dayEndRowLevel(int n) {
    return 'nív. $n';
  }

  @override
  String dayEndNextLine(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais $n pontos em $subject',
      one: 'Mais um ponto em $subject',
    );
    return '$_temp0';
  }

  @override
  String dayEndNextTier(String tier) {
    return 'e passas a ser $tier.';
  }

  @override
  String dayEndNextLevel(int n) {
    return 'e chegas ao nível $n.';
  }

  @override
  String get dayEndGo => 'Até amanhã';

  @override
  String get improvingKickerFirst => 'A tua primeira semana';

  @override
  String get improvingKicker => 'Os últimos dias';

  @override
  String improvingTitle(String subject) {
    return 'Respondes melhor em $subject.';
  }

  @override
  String get improvingTitleAll => 'Respondes melhor.';

  @override
  String get improvingOutOf => 'em 10';

  @override
  String improvingDelta(int n, String day) {
    return '+$n desde $day';
  }

  @override
  String get improvingCaption => 'respostas certas nos últimos dias';

  @override
  String get improvingToday => 'Hoje';

  @override
  String get improvingAlso => 'Aqui também';

  @override
  String improvingRowOutOf(int n) {
    return '$n em 10';
  }

  @override
  String get improvingGo => 'Continuar';

  @override
  String get weekGoalKicker => 'Esta semana';

  @override
  String weekGoalTitle(String w) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'zero': 'Ainda nenhum dia.',
      'one': 'Um dia em sete.',
      'two': 'Dois dias em sete.',
      'three': 'Três dias em sete.',
      'four': 'Quatro dias em sete.',
      'five': 'Cinco dias em sete.',
      'six': 'Seis dias em sete.',
      'other': 'Sete dias em sete.',
    });
    return '$_temp0';
  }

  @override
  String weekGoalNeed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais $n dias e a semana fica completa.',
      one: 'Mais um dia e a semana fica completa.',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalFull => 'Objetivo da semana cumprido.';

  @override
  String get weekGoalMissed =>
      'Esta já não fica completa. Segunda-feira recomeça.';

  @override
  String get weekGoalToday => 'hoje';

  @override
  String weekGoalRun(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n semanas completas seguidas',
      one: 'Uma semana completa',
      zero: 'Nenhuma semana completa ainda',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalRunNext => 'Esta pode ser a próxima.';

  @override
  String weekGoalJollies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n proteções. ',
      one: '1 proteção. ',
      zero: 'Ainda nenhuma proteção. ',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalJollyHow =>
      'Cada uma cobre um dia falhado. Ganhas uma por cada semana completa.';

  @override
  String get weekGoalGo => 'Continuar';

  @override
  String weekGoalNudgeTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'A partir de amanhã, $n dias para a semana completa',
      one: 'Um dia para a semana completa',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalNudgeBody => 'Amanhã, cinco cartas bastam.';

  @override
  String get journeyChapterWeekGoal => 'O objetivo da semana';

  @override
  String get journeyChapterLevels => 'Níveis';

  @override
  String get lessHintTitle => 'Não te interessa?';

  @override
  String lessHintBody(String subject) {
    return 'Arrasta para baixo. A partir de amanhã, menos cartas de $subject.';
  }

  @override
  String get lessHintOk => 'Percebi';

  @override
  String lessToast(String subject) {
    return 'Menos cartas de $subject';
  }

  @override
  String get lessToastWhen => 'A partir de amanhã';

  @override
  String understoodLess(String subject) {
    return 'Menos $subject.';
  }

  @override
  String understoodMonth(int after, int before) {
    return 'A partir de amanhã, cerca de $after por mês em vez de $before. O espaço fica para os teus outros temas.';
  }

  @override
  String get understoodOk => 'Está bem';

  @override
  String get understoodChange => 'Mudar a mistura';

  @override
  String get suggestEyebrow => 'Esta semana';

  @override
  String suggestLine(int n, String genre) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Leste até ao fim $n cartas sobre $genre.',
      one: 'Leste até ao fim uma carta sobre $genre.',
    );
    return '$_temp0';
  }

  @override
  String suggestMore(String genre) {
    return 'Mais $genre';
  }

  @override
  String get suggestNo => 'Não, obrigado';

  @override
  String suggestDone(String genre) {
    return 'Mais $genre a partir de amanhã';
  }

  @override
  String get skillsHubTitle => 'Competências';

  @override
  String get skillsHubLine => 'Não o que sabes: o que sabes fazer.';

  @override
  String get skillsHubTop => 'A mais treinada';

  @override
  String skillsHubWeek(String n) {
    return '$n esta semana';
  }

  @override
  String get skillsHubPick => 'Escolhe o que treinar';

  @override
  String get skillMoves => 'O que treina';

  @override
  String skillMoveRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n cartas lidas',
      one: '1 carta lida',
      zero: 'A descobrir',
    );
    return '$_temp0';
  }

  @override
  String get skillCards => 'Cartas';

  @override
  String get skillBooks => 'Livros para a treinar';

  @override
  String get skillBooksStart => 'Começa aqui';

  @override
  String get skillTodayDone => 'O treino de hoje está feito.';

  @override
  String get skillTodayMore => 'Continuar a treinar';

  @override
  String get skillMoveNew => 'Ainda por experimentar';

  @override
  String get skillTrain => 'Treina 5 minutos';

  @override
  String get areaCanDo => 'O que vais saber fazer';

  @override
  String get areaContinue => 'Continuar o caminho';

  @override
  String get areaStart => 'Começar o caminho';

  @override
  String get areaStepDone => 'Feito';

  @override
  String get firstPairsTitle => 'Qual abririas?';

  @override
  String get firstPairsBody =>
      'Toca na que mais te puxa. Quatro escolhas rápidas.';

  @override
  String get firstPairsNeither => 'Nenhuma das duas';

  @override
  String get firstMirrorTitle => 'Eis o que percebemos de ti';

  @override
  String firstMirrorLoves(String subjects) {
    return 'O que te atrai: $subjects.';
  }

  @override
  String get firstMirrorOpen =>
      'Tudo te interessa, por isso começamos com um pouco de tudo.';

  @override
  String get firstMirrorToday =>
      'As tuas cinco de hoje partem daí. A cada dia de leitura, ficam mais parecidas contigo.';

  @override
  String get firstMirrorWhen => 'A que horas te dá jeito amanhã?';

  @override
  String get firstMirrorFix => 'Não sou eu. Corrigir';

  @override
  String get skillsPickLine => 'Escolhe em que queres melhorar.';

  @override
  String get sixthMore => 'Não acaba nas cinco.';

  @override
  String get sixthMoreLine =>
      'Novas cartas e livros esperam por ti em Explorar.';

  @override
  String get goalsTitle => 'Cursos';

  @override
  String get goalsLine => 'Um objetivo cada, passo a passo.';

  @override
  String goalStep(int n) {
    return 'Passo $n';
  }

  @override
  String get goalFirst => 'Em que ponto estás?';

  @override
  String get goalFirstLine => 'Três perguntas antes de começares';

  @override
  String get goalProve => 'Prova-o';

  @override
  String get goalProveLine => 'Perguntas novas, sem ajuda';

  @override
  String get goalStart => 'Começar';

  @override
  String get goalGoOn => 'Continuar';

  @override
  String get goalUnlock => 'Desbloqueia todos os cursos';

  @override
  String get goalFreeLine =>
      'O primeiro curso que começares é grátis, por inteiro.';

  @override
  String goalScore(int n, int m) {
    return '$n de $m';
  }

  @override
  String get goalBefore => 'Antes';

  @override
  String get goalNow => 'Agora';

  @override
  String get goalNotYet => 'Ainda não.';

  @override
  String get goalNotYetLine => 'Revê os passos e tenta perguntas novas.';

  @override
  String get goalAgain => 'Rever';

  @override
  String get goalNext => 'Escolhe o próximo curso';

  @override
  String get goalReached => 'Objetivo alcançado';

  @override
  String get goalSaid => 'A tua primeira resposta';

  @override
  String get goalTry => 'Experimenta';

  @override
  String get goalLater => 'Uma semana depois';

  @override
  String get goalLaterLine => 'Para ver se ficou contigo';

  @override
  String get goalKept => 'Ficou contigo.';

  @override
  String get hardTitle => 'A maioria erra';

  @override
  String get hardLine => 'E tu?';

  @override
  String get hardRight => 'acertaram';

  @override
  String get journeySaySure => 'A certeza que declaras';

  @override
  String get journeyAreRight => 'Quantas vezes acertas';

  @override
  String get newsAsk => 'Pergunta sobre esta notícia';

  @override
  String get newsAskMatters => 'Porque é que importa?';

  @override
  String get newsAskNext => 'O que se segue?';

  @override
  String get newsAskMe => 'O que muda para mim?';

  @override
  String get newsAskMore => 'Pergunta outra coisa…';

  @override
  String get newsAskNote => 'Escrito por IA. Pode errar.';

  @override
  String lessonUpNext(int n, int total) {
    return 'A seguir · Lição $n de $total';
  }

  @override
  String firstDayOfGoal(String n, String goal) {
    return '$n de $goal';
  }

  @override
  String get aiWordsTitle => 'Podemos enviar isto ao Claude?';

  @override
  String get aiWordsBody =>
      'O que escreves vai para o Claude, a IA da Anthropic, sem o teu nome. Para a nota da semana vão também os teus números. Muda de ideias quando quiseres: Perfil → Definições.';

  @override
  String get aiWordsYes => 'Sim, envia';

  @override
  String get aiWordsRow => 'Perguntas à IA';

  @override
  String get aiWordsRowLine =>
      'O que escreves ao assistente, e os teus números para a nota da semana, vão para o Claude, a IA da Anthropic. Nunca o teu nome.';

  @override
  String get perkListenTitle => 'Ouve em vez de ler';

  @override
  String get perkListenLine =>
      'As cinco do dia e os livros, lidos em inglês, mesmo com o ecrã bloqueado.';

  @override
  String paywallFiveDiff(int n) {
    return 'Grátis, $n das 5 são escolhidas para ti. Com Astute+, as 5.';
  }

  @override
  String get paywallListenTitle => 'Ouve as cinco,\ntodos os dias.';

  @override
  String get paywallListenMark => 'as cinco,';

  @override
  String get paywallListenLine =>
      'Grátis, a primeira do dia. Com Astute+, as cinco, e os livros.';

  @override
  String get paywallAskTitle => 'Pede que te expliquem\ncada carta.';

  @override
  String get paywallAskMark => 'cada carta.';

  @override
  String get paywallAskLine =>
      'Responde uma IA: em palavras simples, dos dois lados, ou à tua pergunta.';

  @override
  String get paywallBooksTitle => 'Cada livro,\nem 15 minutos.';

  @override
  String get paywallBooksMark => '15 minutos.';

  @override
  String get paywallBooksLine =>
      'Grátis, os livros da semana. Com Astute+, todos, para ler ou ouvir.';

  @override
  String get restoreShort => 'Restaurar';

  @override
  String get termsShort => 'Termos';

  @override
  String get privacyShort => 'Privacidade';

  @override
  String get playerOptions => 'Mais opções';

  @override
  String get playerAtEnd => 'No fim';

  @override
  String get playerAtTheEnd => 'No fim';

  @override
  String get playerQueue => 'Fila';

  @override
  String get playerUpNext => 'A seguir';

  @override
  String get playerNothingNext => 'Não há nada a seguir';

  @override
  String playerItems(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n áudios',
      one: '1 áudio',
      zero: '$n áudios',
    );
    return '$_temp0';
  }

  @override
  String get playerAutoplay => 'Automático';

  @override
  String get playerPlayNow => 'Ouvir agora';

  @override
  String get playerPlayNext => 'Ouvir a seguir';

  @override
  String get playerRemove => 'Tirar da fila';

  @override
  String get playerRestart => 'Ouvir do início';

  @override
  String get playerQueueEmpty => 'Adiciona lições com “Ouvir a seguir”.';

  @override
  String get playerCourseEnds => 'O curso acaba aqui.';

  @override
  String get playerStarted => 'começada';

  @override
  String get playerSleepTimer => 'Temporizador';

  @override
  String playerStopsIn(String time) {
    return 'Para em $time';
  }

  @override
  String get playerSleepLine => 'A voz vai baixando. Depois continuas daí.';

  @override
  String get playerSleepOff => 'Desligado';

  @override
  String get playerSleepTurnOff => 'Desligar';

  @override
  String get playerMinUnit => 'min';

  @override
  String get playerHourUnit => 'hora';

  @override
  String playerMinutesSaid(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n minutos',
      one: '1 minuto',
      zero: '$n minutos',
    );
    return '$_temp0';
  }

  @override
  String get playerHourSaid => '1 hora';

  @override
  String get playerEndLesson => 'Fim desta lição';

  @override
  String get playerEndPart => 'Fim desta parte';

  @override
  String get playerEndPartShort => 'No fim';

  @override
  String playerLessonIn(int n, String course) {
    return 'Lição $n · $course';
  }

  @override
  String get courseInProgress => 'EM CURSO';

  @override
  String get cardHint => 'PISTA';

  @override
  String get recordShareTitle => 'Partilha o teu registo';

  @override
  String get recordSharePrivate => 'Só tu vês as tuas respostas';

  @override
  String get recordCardHead => 'O MEU REGISTO';

  @override
  String recordSaid(String pct) {
    return 'Estava seguro a $pct';
  }

  @override
  String recordRight(String pct) {
    return 'Acertei em $pct das vezes.';
  }

  @override
  String recordEven(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Calibrado, a $n pontos',
      one: 'Calibrado, a 1 ponto',
      zero: 'Calibrado, a $n pontos',
    );
    return '$_temp0';
  }

  @override
  String recordOver(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Seguro a mais em $n pontos',
      one: 'Seguro a mais em 1 ponto',
      zero: 'Seguro a mais em $n pontos',
    );
    return '$_temp0';
  }

  @override
  String recordUnder(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Seguro a menos em $n pontos',
      one: 'Seguro a menos em 1 ponto',
      zero: 'Seguro a menos em $n pontos',
    );
    return '$_temp0';
  }

  @override
  String recordCalls(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n respostas',
      one: '1 resposta',
      zero: '$n respostas',
    );
    return '$_temp0';
  }

  @override
  String recordMissing(String what) {
    return 'Ainda me escapa: $what';
  }

  @override
  String recordShareWords(String calls, int said, int right, String verdict) {
    return 'O meu juízo, medido em $calls:\n\nEstava seguro a $said%.\nAcertei em $right% das vezes.\n$verdict.\n\nE o teu, quão perto ficaria?';
  }

  @override
  String get notifyDailyName => 'Cartas do dia';

  @override
  String get notifyDailyLine => 'O aviso de que as tuas cinco estão prontas.';

  @override
  String get notifyVoiceName => 'Lições em voz alta';

  @override
  String get notifyVoiceLine => 'O que está a tocar, com os controlos.';

  @override
  String get firstDaysTitle => 'Os teus primeiros dias';

  @override
  String get firstDaysBest => 'A melhor carta até agora';

  @override
  String get firstOfferPlusLineAi =>
      'As cinco cartas escolhidas para ti, todos os cursos, livros em 15 minutos e um assistente para cada carta.';

  @override
  String get skillsAskLine =>
      'Em Explorar vais encontrar cartas e livros para isso. Podes mudar quando quiseres no Perfil.';

  @override
  String get sixthCourseFree => 'O teu primeiro curso é grátis.';

  @override
  String get settingsTitle => 'Definições';

  @override
  String pathChapterOf(int n, int total) {
    return 'Capítulo $n de $total';
  }

  @override
  String pathStepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n passos',
      one: '1 passo',
    );
    return '$_temp0';
  }

  @override
  String pathMoreSteps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais $n passos',
      one: 'Mais 1 passo',
    );
    return '$_temp0';
  }

  @override
  String pathQuestionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n perguntas',
      one: '1 pergunta',
    );
    return '$_temp0';
  }

  @override
  String get pathCheck => 'Põe-te à prova';

  @override
  String get pathWalked => 'Terminaste este caminho.';

  @override
  String get pathFreeNote => 'O primeiro passo de cada caminho é grátis.';

  @override
  String get pathOpenAll => 'Abrir todos os caminhos';

  @override
  String get pathStepDone => 'Passo concluído.';

  @override
  String get pathChapterDone => 'Capítulo concluído.';

  @override
  String get pathBack => 'Voltar ao caminho';

  @override
  String pathStepMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mais $n cartões neste passo',
      one: 'Mais um cartão neste passo',
    );
    return '$_temp0';
  }

  @override
  String get pathStepMoreLine =>
      'Com o Astute+ cada caminho é teu, do primeiro passo ao último.';

  @override
  String get pathCheckAll => 'Ficou-te tudo.';

  @override
  String get pathCheckMost => 'Ficou-te quase tudo.';

  @override
  String get pathCheckSome =>
      'Alguma coisa escapou-te. Relê o capítulo e tenta outras perguntas.';

  @override
  String get pathCheckAgain => 'Tentar outras perguntas';

  @override
  String get yourPaths => 'Os teus caminhos';

  @override
  String get everyPath => 'Todos os caminhos';

  @override
  String get booksAndCourses => 'Livros e cursos';

  @override
  String get craftingFive => 'A escolher as tuas primeiras cinco…';

  @override
  String get giftEndRight => 'respostas certas';

  @override
  String giftEndSubjects(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'temas',
      one: 'tema',
    );
    return '$_temp0';
  }

  @override
  String get giftLossBooks =>
      'Os livros grátis da semana e o teu primeiro curso. Os outros ficam no Astute+.';

  @override
  String get topTenTitle => 'O top 10 da Astute';

  @override
  String get topTenLine => 'As dez a mostrar primeiro a um amigo.';

  @override
  String get topTenLineMonday =>
      'As dez a mostrar a um amigo. Novas todas as segundas.';

  @override
  String get topTenAllRead => 'As dez já estão lidas.';

  @override
  String get topTenAllReadMonday =>
      'As dez já estão lidas. Na segunda há outras dez.';

  @override
  String dailyTomorrow(String what) {
    return 'Amanhã: $what';
  }

  @override
  String pathFirst(String step) {
    return 'Primeiro, $step.';
  }

  @override
  String get pathFirstLine =>
      'No plano gratuito, cada passo abre quando terminas o anterior. Com o Astute+ podes saltar à frente.';

  @override
  String get pathSkipAhead => 'Saltar à frente com o Astute+';

  @override
  String get booksOfTheWeek => 'Livros da semana';

  @override
  String get booksNewMonday => 'Novos todas as segundas';

  @override
  String threeGotWrong(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said em $of erraram',
      zero: 'Todos os outros também acertaram',
    );
    return '$_temp0';
  }

  @override
  String threeGotWrongToo(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$said em $of também erraram',
      zero: 'Todos os outros acertaram',
    );
    return '$_temp0';
  }

  @override
  String threeCloserThan(int beaten, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      beaten,
      locale: localeName,
      other: 'Mais perto do que $said em $of',
      zero: 'Todos os outros ficaram mais perto',
    );
    return '$_temp0';
  }

  @override
  String get threeAmongFirst => 'És das primeiras pessoas a responder hoje';

  @override
  String get widgetStreakTitle => 'Dias seguidos';

  @override
  String get nudgeAnswerTitle => 'Já há resposta';

  @override
  String get trialEndEyebrow => 'Os teus dias grátis terminaram';

  @override
  String courseNextIn(String subject) {
    return 'A seguir em $subject';
  }

  @override
  String get courseAnother => 'Escolher outro';

  @override
  String get pathLabel => 'Caminho';

  @override
  String chaptersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n capítulos',
      one: '1 capítulo',
    );
    return '$_temp0';
  }

  @override
  String pathStepOf(int at, int of) {
    return 'Passo $at de $of';
  }

  @override
  String get pathNextStep => 'Passo seguinte';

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
  String get startReadySilent => 'Desligado';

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
  String get pathWhole => 'O caminho todo';

  @override
  String get pathWhereYouAre => 'Voltar ao ponto onde estás';

  @override
  String get pathNextTopic => 'Próximo tema';

  @override
  String pathTopicOf(int n, int total) {
    return 'Tema $n de $total';
  }

  @override
  String get lessonDraft => 'Esta lição ainda está a ser escrita.';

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
