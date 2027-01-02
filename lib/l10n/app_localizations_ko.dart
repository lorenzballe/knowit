// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appName => 'Astute';

  @override
  String get plusName => 'Astute+';

  @override
  String get tabToday => '오늘';

  @override
  String get tabExplore => '탐색';

  @override
  String get tabProfile => '프로필';

  @override
  String couldNotSignInCarryOn(String label) {
    return '$label(으)로 로그인할 수 없습니다. 계정 없이 계속할 수 있어요.';
  }

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일',
      one: '1일',
    );
    return '$_temp0';
  }

  @override
  String get freezeKeptStreak => '프리즈가 연속 기록을 지켰어요';

  @override
  String countWord(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': '1',
      '2': '2',
      '3': '3',
      '4': '4',
      '5': '5',
      '6': '6',
      '7': '7',
      '8': '8',
      '9': '9',
      '10': '10',
      'other': '$n',
    });
    return '$_temp0';
  }

  @override
  String dayTitle(int n) {
    return '$n일째';
  }

  @override
  String shelfEyebrow(String word) {
    return '오늘의 $word장';
  }

  @override
  String get tapToFlip => '탭하여 뒤집기';

  @override
  String get shareThisCard => '이 카드 공유';

  @override
  String get removeFromSaved => '보관에서 빼기';

  @override
  String get saveThisPill => '이 카드 보관';

  @override
  String get shareThisPill => '이 카드 공유';

  @override
  String get share => '공유';

  @override
  String cardOf(int k, int n) {
    return '$n장 중 $k번째';
  }

  @override
  String tomorrowsFiveOpenIn(String when) {
    return '내일의 다섯 장 · $when 후';
  }

  @override
  String topicOpensTomorrow(String topic, String when) {
    return '내일은 $topic부터 · $when 후';
  }

  @override
  String get exploreTodaysBest => '오늘의 베스트 보기';

  @override
  String magicUnlock(int days) {
    return '$days일 무료로 시작하기';
  }

  @override
  String get getPlus => 'Astute+ 시작하기';

  @override
  String nothingInYet(String subject) {
    return '$subject에는 아직 아무것도 없어요.';
  }

  @override
  String get here => '이 섹션';

  @override
  String get todaysShelf => '오늘의 선반';

  @override
  String get sameForEveryone => '모두에게 같고, 오늘만';

  @override
  String becauseSitsAtFull(String name) {
    return '$name이(가) 최대이기 때문에';
  }

  @override
  String get olderFromTurnedUp => '올려둔 주제의 오래된 카드';

  @override
  String moreOn(String name) {
    return '$name 더 보기';
  }

  @override
  String get subjectReadMost => '가장 많이 읽은 주제';

  @override
  String monthOf(String name) {
    return '$name의 한 달';
  }

  @override
  String get somewhereToStart => '오늘이 아닌 출발점';

  @override
  String get searchEveryCard => '모든 카드 검색';

  @override
  String nothingForYet(String query) {
    return '‘$query’에 해당하는 카드가 아직 없어요.';
  }

  @override
  String matching(int n) {
    return '$n장 일치';
  }

  @override
  String get all => '전체';

  @override
  String get theArchive => '아카이브';

  @override
  String results(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n개 결과',
      one: '1개 결과',
    );
    return '$_temp0';
  }

  @override
  String cardsTapADay(int n) {
    return '카드 $n장. 날짜를 탭하여 여세요.';
  }

  @override
  String get whatYouHaveCovered => '지금까지 다룬 것';

  @override
  String searchNCards(int n) {
    return '$n장에서 검색';
  }

  @override
  String get cancel => '취소';

  @override
  String nCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n장',
      one: '1장',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => '어제';

  @override
  String get noPillsMatchFilter => '이 필터에 맞는 카드가 아직 없어요.';

  @override
  String nothingForTryTopic(String query) {
    return '‘$query’에 해당하는 것이 없어요. 주제로 찾아보세요.';
  }

  @override
  String get saved => '보관함';

  @override
  String get removedFromSaved => '보관에서 뺐어요.';

  @override
  String get undo => '되돌리기';

  @override
  String get nothingKeptYet => '아직 보관한 것이 없어요';

  @override
  String nInTopic(int n, String topic) {
    return '$topic에 $n장';
  }

  @override
  String get keepTheOnesYoullUse => '정말 쓸 것만 보관하세요';

  @override
  String get backToTodaysFive => '오늘의 다섯 장으로';

  @override
  String get archive => '아카이브';

  @override
  String get yourWeek => '이번 주';

  @override
  String get nothingThisWeekYet => '이번 주는 아직 비어 있어요. 다섯 장이 시작입니다.';

  @override
  String keptDaysOfSeven(int days) {
    return '달성 — 7일 중 $days일.';
  }

  @override
  String daysOfSevenFiveKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '7일 중 $days일.',
      one: '7일 중 1일.',
    );
    return '$_temp0 5일이면 이번 주 달성입니다.';
  }

  @override
  String get howSureAgainstHowRight => '얼마나 확신했나, 얼마나 맞았나';

  @override
  String get sureAndWrong => '확신했지만 틀린';

  @override
  String get worthGoingBackTo =>
      '다시 볼 가치가 있는 카드. 확신했던 것을 틀리는 것은 내가 정말 무엇을 믿는지 알아내는 유일하게 값싼 방법입니다.';

  @override
  String get whereThisIsGoing => '앞으로의 방향';

  @override
  String ofNRight(int n) {
    return '$n문제 중 정답';
  }

  @override
  String get sayHowSureOnMore =>
      '몇 문제 더 확신 정도를 말해 주면, 그 확신이 얼마나 가치 있는지 앱이 알려줄게요.';

  @override
  String confidenceOff(int gap) {
    return '확신이 실제로 아는 것보다 $gap포인트 벗어났어요.';
  }

  @override
  String confidenceClosing(int gap, int before) {
    return '확신의 오차는 $gap포인트, 지난주는 $before. 간격이 좁아지고 있어요.';
  }

  @override
  String confidenceOpened(int gap, int before) {
    return '확신의 오차는 $gap포인트, 지난주는 $before. 간격이 벌어졌어요.';
  }

  @override
  String nextRung(String name) {
    return '다음: $name';
  }

  @override
  String youSaidPercentSure(int n) {
    return '확신 $n%라고 답함';
  }

  @override
  String rungName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': '첫째 날',
      'reading': '읽기',
      'answering': '답하기',
      'saying_how_sure': '확신 말하기',
      'calibrated': '보정됨',
      'holding': '유지',
      'sharp': '예리함',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String rungClaim(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': '누구나 여기서 시작합니다.',
      'reading': '습관이 시작됐어요.',
      'answering': '카드를 뒤집기 전에 답을 정합니다.',
      'saying_how_sure': '안다고 생각하는 것에 숫자를 붙입니다.',
      'calibrated': '안다고 말하는 것을, 정말 압니다.',
      'holding': '몇 주가 지나도 남아 있습니다.',
      'sharp': '확신해야 할 때 확신하고, 확신할 때 맞습니다.',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String stepRead(int n) {
    return '$n장 더 읽기';
  }

  @override
  String stepAnswer(int n) {
    return '$n장 더 답하기';
  }

  @override
  String stepJudge(int n) {
    return '확신 정도와 함께 $n번 더 답하기';
  }

  @override
  String stepHold(int n) {
    return '$n장 더 유지하기';
  }

  @override
  String stepGap(int gap, int target) {
    return '확신 오차 $gap포인트 — $target포인트면 충분';
  }

  @override
  String stepBeforeJudged(int n) {
    return '앱이 확신을 평가하기까지 $n번의 답';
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
      'curiosity': '호기심',
      'observation': '관찰력',
      'method': '논리',
      'judgement': '판단력',
      'insight': '통찰력',
      'discernment': '분별력',
      'acumen': '혜안',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get levelUpTitle => '새 레벨';

  @override
  String levelUpGain(String skill, String n) {
    return '이번 주 가장 많이 오른 능력: $skill, $n';
  }

  @override
  String levelUpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '지금까지 답변 $n개',
    );
    return '$_temp0';
  }

  @override
  String get levelLabel => '레벨';

  @override
  String levelPointsTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$level까지 $n점',
    );
    return '$_temp0';
  }

  @override
  String levelAnswersTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$level까지 답변 $n개',
    );
    return '$_temp0';
  }

  @override
  String get levelTop => '최고 레벨';

  @override
  String get levelShareTitle => '레벨 공유하기';

  @override
  String get signOutQuestion => '로그아웃할까요?';

  @override
  String get signOutBody => '연속 기록, 보관한 카드, 기록은 계정에 남습니다. 이 기기에서만 지워집니다.';

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get deletingAccount => '계정을 삭제하는 중…';

  @override
  String get deleteAccountQuestion => '계정을 삭제할까요?';

  @override
  String deleteAccountBody(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': '구독은 App Store 설정에서 관리하세요.',
      'google': '구독은 Google Play의 ‘결제 및 정기 결제’에서 관리하세요.',
      'other': '구독은 구매한 스토어에서 관리하세요.',
    });
    return '계정과 백업이 영구적으로 삭제되고 이 기기는 처음부터 다시 시작합니다. Astute+ 구독은 해지되지 않습니다. $_temp0';
  }

  @override
  String get deleteAccountConfirm => '영구 삭제';

  @override
  String get accountDeleted => '계정이 삭제되었습니다.';

  @override
  String get couldNotDeleteAccount => '계정을 삭제하지 못했습니다. 잠시 후 다시 시도하세요.';

  @override
  String get signOut => '로그아웃';

  @override
  String get signedInRecordOnAccount => '로그인됐어요. 연속 기록과 기록이 이제 계정에 있어요.';

  @override
  String couldNotSignInWith(String label) {
    return '$label(으)로 로그인할 수 없습니다.';
  }

  @override
  String get signInNotAvailableBuild => '이 빌드에서는 로그인을 사용할 수 없어요.';

  @override
  String get startOverQuestion => '처음부터 다시 할까요?';

  @override
  String get startOverBody =>
      '이 기기의 모든 것(연속 기록, 보관한 카드, 답, 판단 기록, 주제, 요금제)을 지우고 소개를 다시 엽니다.';

  @override
  String get wipeIt => '지우기';

  @override
  String get yourRecord => '내 기록';

  @override
  String get profileTodayFive => '오늘의 다섯 장';

  @override
  String profileTodayOf(int read, int of) {
    return '$of장 중 $read장';
  }

  @override
  String profileTodayToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n장 남음',
    );
    return '$_temp0';
  }

  @override
  String get profileJourneyScores => '모든 점수를 주 단위로';

  @override
  String profileInARowLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '일 연속');
    return '$_temp0';
  }

  @override
  String get profileWeekTitle => '최근 7일';

  @override
  String profileWeekPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '점');
    return '$_temp0';
  }

  @override
  String get appearance => '화면';

  @override
  String get themeLight => '라이트';

  @override
  String get themeDark => '다크';

  @override
  String get themeSystem => '시스템';

  @override
  String get yourTopics => '내 주제';

  @override
  String get edit => '편집';

  @override
  String get howWellYouKnowYourself => '나를 얼마나 아는가';

  @override
  String get journeyButtonLine => '나의 레벨, 계속 놓치는 수, 질문으로 돌아보는 한 주';

  @override
  String get isTheGapClosing => '간격이 좁아지고 있나요?';

  @override
  String get movesYouKeepMissing => '계속 놓치는 수';

  @override
  String get dailyNudge => '매일 알림';

  @override
  String everyDayAt(String time) {
    return '매일 $time';
  }

  @override
  String get yourFivePillsBeforeCoffee => '첫 커피 전에, 카드 다섯 장.';

  @override
  String get browserOnlySpeaksOpen =>
      '브라우저는 열려 있을 때만 말할 수 있어서, 이건 휴대폰 버전이 필요해요.';

  @override
  String get nudgeOff => '알림 꺼짐.';

  @override
  String nudgeOnEveryDayAt(String time) {
    return '알림 켜짐, 매일 $time.';
  }

  @override
  String get nudgeOnSystemSaidNo =>
      '알림은 켜져 있지만 시스템이 거부했어요. 설정에서 Astute 알림을 허용하세요.';

  @override
  String get nudgeOnNeedsPhone => '알림 켜짐. 전달에는 휴대폰 버전이 필요해요.';

  @override
  String savedN(int n) {
    return '보관함 · $n';
  }

  @override
  String get yourCards => '내 카드';

  @override
  String get emptyLikedHint => '마음에 드는 카드를 길게 누르세요';

  @override
  String get emptySavedHint => '카드의 북마크를 누르세요';

  @override
  String get lastSevenDays => '최근 7일';

  @override
  String get accountSection => '계정';

  @override
  String get aboutSection => '정보';

  @override
  String get manageSubscription => '구독 관리';

  @override
  String get howPillsAreWritten => '카드는 이렇게 씁니다';

  @override
  String get howTitle => '여기 있는 모든 카드는 AI 모델이 씁니다.';

  @override
  String get howIntro => '나중에 알게 되기보다 처음부터 말씀드리고 싶어요. 카드가 여러분에게 오기까지의 과정입니다.';

  @override
  String get howStep1Title => 'AI로 씁니다';

  @override
  String get howStep1Line =>
      '모든 카드는 하나의 지침을 따릅니다. 던질 가치가 있는 질문, 이유를 말해 주는 답, 다시 쓸 수 있는 한 수.';

  @override
  String get howStep2Title => '출처를 달고, 비평가가 읽습니다';

  @override
  String get howStep2Line =>
      '모든 카드는 사실의 출처를 밝히고, 네 장 중 세 장은 한 번 탭으로 원문을 열 수 있어 직접 확인할 수 있어요. 대부분은 비평가 역할을 하는 두 번째 모델이 읽고, 확인하지 못한 것은 사람이 검토하는 목록에 올라가요. 그 목록은 아직 비어 있지 않아요.';

  @override
  String get howStep3Title => '매일 아침 다섯 장';

  @override
  String get howStep3Line =>
      '고른 주제에서, 아직 읽지 않은 카드를 보내요. 맞힌 카드는 기억에 남았는지 보려고 나중에 다시 나와요.';

  @override
  String get howStep4Title => '독자가 정직함을 지킵니다';

  @override
  String get howStep4Line => '충분히 많은 독자가 틀렸다고 하면, 사람이 확인할 때까지 그 카드는 나오지 않습니다.';

  @override
  String get howReportTitle => '틀린 내용을 찾으셨나요?';

  @override
  String get howReportLine => '카드 출처 옆의 깃발을 누르면 신고할 수 있어요.';

  @override
  String get howFoot => '신고는 모두 읽어요. 카드를 변호하기보다 고치는 쪽을 택해요.';

  @override
  String get howCoverCredit => '책 표지는 Open Library 제공, © 각 출판사';

  @override
  String get signingIn => '로그인 중…';

  @override
  String get signInWithApple => 'Apple로 로그인';

  @override
  String get signInWithGoogle => 'Google로 로그인';

  @override
  String acrossNAnswersHowSure(int n) {
    return '$n번의 답에서 확신 정도를 말했어요. 결과는 이렇습니다.';
  }

  @override
  String get perfectlyCalibratedLine =>
      '완벽하게 보정된 사람은 70%라고 말할 때 70%의 확률로 맞습니다.';

  @override
  String get notEnoughAnswersYet => '아직 답이 충분하지 않아요';

  @override
  String get confidenceMatchesAccuracy => '확신이 정확도와 일치해요';

  @override
  String overconfidentBy(int points) {
    return '$points포인트 과신하고 있어요';
  }

  @override
  String underconfidentBy(int points) {
    return '$points포인트 과소평가하고 있어요';
  }

  @override
  String saidPercent(int n) {
    return '답변 $n%';
  }

  @override
  String rightPercentOf(int pct, int right, int count) {
    return '정답 $pct% ($count문제 중 $right)';
  }

  @override
  String moreOfThisToCome(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '이 문맥이 $n개 더',
      one: '이 문맥이 1개 더',
    );
    return '$_temp0';
  }

  @override
  String get seeEveryPrincipleWithPlus => 'Astute plus로 모든 원칙 보기';

  @override
  String moreBeingTracked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n개 더 추적 중',
      one: '1개 더 추적 중',
    );
    return '$_temp0';
  }

  @override
  String get shareMyRecord => '내 기록 공유';

  @override
  String lastCallsAgainstFirst(int n) {
    return '최근 $n번의 판단과 처음 $n번';
  }

  @override
  String closedByPoints(int n) {
    return '$n포인트 좁아짐';
  }

  @override
  String openedByPoints(int n) {
    return '$n포인트 벌어짐';
  }

  @override
  String get holdingSteady => '변동 없음';

  @override
  String get measurementRunningPlus => '측정이 진행 중입니다. Astute+가 어느 방향인지 보여줍니다.';

  @override
  String firstN(int n) {
    return '처음 $n번';
  }

  @override
  String lastN(int n) {
    return '최근 $n번';
  }

  @override
  String get trackingMoreClosely => '확신이 전보다 정확도를 더 가까이 따라가고 있어요.';

  @override
  String get distanceHasGrown => '간격이 커졌어요. 답을 정하기 전에 조금 천천히 갈 만해요.';

  @override
  String get noRealMovementYet => '아직 뚜렷한 변화는 없어요. 며칠이 아니라 몇 주가 걸립니다.';

  @override
  String get seeWhichWay => '방향 보기';

  @override
  String get spotOn => '정확';

  @override
  String pointsOver(int n) {
    return '$n 초과';
  }

  @override
  String pointsUnder(int n) {
    return '$n 부족';
  }

  @override
  String get plusNameCaps => 'ASTUTE+';

  @override
  String trialDaysFree(int days) {
    return '$days일 무료';
  }

  @override
  String get seeThePlans => '요금제 보기';

  @override
  String get recordStartsToday => '내 기록은 오늘 시작됩니다.';

  @override
  String dayWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '일',
      one: '일',
    );
    return '$_temp0';
  }

  @override
  String pillReadWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '장 읽음',
      one: '장 읽음',
    );
    return '$_temp0';
  }

  @override
  String nPillsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n장 읽음',
      one: '1장 읽음',
    );
    return '$_temp0';
  }

  @override
  String nWeeksKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n주 달성',
      one: '1주 달성',
    );
    return '$_temp0';
  }

  @override
  String nComingBack(int n) {
    return '$n장 다시 옴';
  }

  @override
  String nFreezesInHand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '프리즈 $n개',
      one: '프리즈 1개',
    );
    return '$_temp0';
  }

  @override
  String get freePlan => '무료 요금제';

  @override
  String get welcomeBack => '다시 오신 걸 환영해요';

  @override
  String get comebackTitle => '다시 만나서 반가워요.';

  @override
  String get comebackStillYours => '여전히 당신의 것';

  @override
  String bestStreakStillRecord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일',
      one: '1일',
    );
    return '$_temp0이 여전히 최고 기록입니다. 오늘의 다섯 장을 읽으면 카운터가 1부터 다시 시작해요.';
  }

  @override
  String stillMostKeptTopic(String topic) {
    return '$topic은(는) 여전히 가장 많이 보관한 주제예요';
  }

  @override
  String cardsDueBackToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '맞혔던 카드 $n장이 오늘 돌아와요',
      one: '맞혔던 카드 1장이 오늘 돌아와요',
    );
    return '$_temp0';
  }

  @override
  String get startAgainWithTodaysFive => '오늘의 다섯 장으로 다시 시작';

  @override
  String moveMyReminderTo(String time) {
    return '알림을 $time(으)로 옮기기';
  }

  @override
  String dailyNudgeMovedTo(String time) {
    return '매일 알림을 $time(으)로 옮겼어요.';
  }

  @override
  String get reminderAskTitle => '몇 시에 알려 드릴까요?';

  @override
  String get reminderAskLine => '하루에 한 번, 카드 속 질문 하나를 알림으로 보내 드려요.';

  @override
  String get reminderAskTrialLine => '체험이 끝나기 이틀 전에 알려 드려요.';

  @override
  String get reminderAskMorning => '아침';

  @override
  String get reminderAskLunch => '점심';

  @override
  String get reminderAskEvening => '저녁';

  @override
  String get reminderAskOther => '다른 시간';

  @override
  String get reminderAskPick => '직접 선택';

  @override
  String get reminderAskUsual => '평소에 읽는 시간';

  @override
  String get reminderAskYes => '알림 받기';

  @override
  String get reminderAskNotNow => '나중에';

  @override
  String get placeAskTitle => '내가 사는 곳에 관한 카드';

  @override
  String get placeAskLine =>
      '가끔 Astute가 당신이 사는 곳에 관한 카드를 보내 드려요. 그곳의 역사, 과학, 뜻밖의 이야기까지요.';

  @override
  String get placeOnlyCity => '도시 이름만 저장하고, 정확한 위치는 절대 저장하지 않아요.';

  @override
  String get placeAskPreviewLine => '가까운 곳 · 모데나';

  @override
  String get placeAskPreviewQuestion => '기를란디나 탑이 기울어 있어요. 얼마나 기울었을까요?';

  @override
  String get placeAskYes => '내 위치 사용';

  @override
  String get placeAskNotNow => '나중에';

  @override
  String get placeRowTitle => '사는 곳';

  @override
  String get placeRowOff => '꺼짐';

  @override
  String get placeRowOffLine => '켜면 사는 곳에 관한 카드를 받을 수 있어요.';

  @override
  String get placeSwitchOn => '켜기';

  @override
  String get placeUseNow => '지금 내 위치 사용';

  @override
  String get placeRemove => '삭제';

  @override
  String placeSetTo(String place) {
    return '사는 곳: $place';
  }

  @override
  String get placeRemoved => '삭제했어요. Astute는 이제 사는 곳을 저장하지 않아요.';

  @override
  String get placeNotFound => '지금은 위치를 찾지 못했어요. 다른 날 다시 시도할게요.';

  @override
  String get placeDeniedNote => '괜찮아요. 언제든 프로필에서 켤 수 있어요.';

  @override
  String get placeServicesOff => '이 휴대폰의 위치 서비스가 꺼져 있어요. 설정에서 켠 다음 다시 시도하세요.';

  @override
  String get placeNotHere => '이 기기에서는 위치를 알 수 없어요.';

  @override
  String get notifSettingsTitle => 'Astute 알림이 꺼져 있어요';

  @override
  String get notifSettingsBody =>
      '휴대폰은 한 번만 물어봐요. 설정에서 알림을 허용하면 매일 다섯 장이 도착해요.';

  @override
  String get placeSettingsTitle => 'Astute의 위치 접근이 꺼져 있어요';

  @override
  String get placeSettingsBody =>
      '사는 곳에 관한 카드를 받으려면 설정에서 Astute의 위치 접근을 허용하세요. 도시 이름만 저장해요.';

  @override
  String get placeSettingsOpen => '설정 열기';

  @override
  String trialWarningTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ 체험이 $days일 후에 끝나요.',
      one: 'Astute+ 체험이 내일 끝나요.',
      zero: 'Astute+ 체험이 오늘 끝나요.',
    );
    return '$_temp0';
  }

  @override
  String trialWarningBody(String date, String price, String path) {
    return '$date부터 연간 구독이 $price에 시작돼요. 계속하려면 아무것도 하지 않아도 돼요. 해지하려면: $path';
  }

  @override
  String trialEndsNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '체험이 $days일 후에 끝나요',
      one: '체험이 내일 끝나요',
      zero: '체험이 오늘 끝나요',
    );
    return '$_temp0';
  }

  @override
  String get trialNoticeManage => '관리';

  @override
  String subjectsInTheMix(int n, int total) {
    return '$total개 주제 중 $n개가 믹스에';
  }

  @override
  String get mixLeaveOut => '빼기';

  @override
  String get mixPutBack => '다시 넣기';

  @override
  String get lovesTitle => '좋아하는 세 가지를 골라요';

  @override
  String get lovesLine => '프로필에서 언제든 바꿀 수 있어요.';

  @override
  String lovesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n / 3',
      zero: '세 가지까지 탭하세요',
    );
    return '$_temp0';
  }

  @override
  String get skipsTitle => '빼고 싶은 주제가 있나요?';

  @override
  String skipsFull(int n) {
    return '최대 $n개예요. 탭하면 되돌려요.';
  }

  @override
  String get lovesFull => '최대 세 가지예요. 하나를 탭해서 빼 주세요.';

  @override
  String get lovesProfileTitle => '좋아하는 주제';

  @override
  String get lovesProfileNone => '아직 없어요. 세 가지까지 고르면 더 자주 나와요.';

  @override
  String get lovesEditLine => '세 가지까지. 매일 다섯 장에 더 자주 나와요.';

  @override
  String get next => '다음';

  @override
  String get whatShouldWeTalkAbout => '무엇에 대해 이야기할까요?';

  @override
  String get fivePillsADayPick =>
      '하루 다섯 장, 매일 아침 새로운 카드. 믹스에 넣을 주제를 고르세요 — 나중에 바꿀 수 있어요.';

  @override
  String startWithNTopics(int n) {
    return '$n개 주제로 시작';
  }

  @override
  String saveNTopics(int n) {
    return '$n개 주제 저장';
  }

  @override
  String pickAtLeastN(int n) {
    return '$n개 이상 고르세요';
  }

  @override
  String get swipeToSeeMore => '밀어서 더 보기';

  @override
  String get introFiveTitle => '하루 다섯 장의 카드';

  @override
  String get introFiveLine => '답하고, 얼마나 확신하는지 말하고, 맞았는지 확인해요.';

  @override
  String get introSureTitle => '얼마나 확신하는지 말해요';

  @override
  String get introSureLine => '그만큼 확신할 때 얼마나 자주 맞히는지 Astute가 보여 줘요.';

  @override
  String get introSourceTitle => '모든 카드에 출처가 있어요';

  @override
  String get introSourceLine => '카드는 AI로 써요. 이렇게 확인합니다.';

  @override
  String get tagline => '왜 그런지 배우고, 내가 아는 것을 얼마나 믿어도 될지 알아보세요';

  @override
  String get continueWithApple => 'Apple로 계속';

  @override
  String get continueWithGoogle => 'Google로 계속';

  @override
  String get startReading => '시작하기';

  @override
  String get haveAnAccount => '이미 계정이 있나요?';

  @override
  String get signInLink => '로그인';

  @override
  String get signInWelcomeTitle => '다시 만나서 반가워요';

  @override
  String get signInWelcomeLine => '로그인하면 연속 기록, 보관한 카드, 기록이 함께 돌아와요.';

  @override
  String get keepStreakOnNewPhone => '새 휴대폰에서도 연속 기록 이어가기';

  @override
  String get keepStreakTitle => '연속 기록 지키기';

  @override
  String get keepStreakLine =>
      '로그인하면 새 휴대폰에서도 여기서 이어갈 수 있어요. 연속 기록, 보관한 카드, 기록까지요.';

  @override
  String get signInNotNow => '나중에';

  @override
  String subjectName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'thinking': '생각',
      'science': '과학',
      'maths': '수학',
      'space': '우주',
      'psychology': '심리학',
      'economics': '경제',
      'technology': '기술',
      'history': '역사',
      'human_body': '인체',
      'philosophy': '철학',
      'pop_culture': '대중문화',
      'nature': '자연',
      'language': '언어',
      'weird_facts': '기묘한 사실',
      'sport': '스포츠',
      'cinema': '영화',
      'music': '음악',
      'art': '예술',
      'medicine': '의학',
      'food': '음식',
      'life': '삶',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get cardsInEnglishNote => '카드는 아직 영어로만 되어 있어요. 앱은 당신의 언어로 표시돼요.';

  @override
  String termsLine(String terms, String privacy) {
    return '계속하면 $terms과 $privacy에 동의하게 됩니다';
  }

  @override
  String get termsLineTerms => '이용약관';

  @override
  String get termsLinePrivacy => '개인정보 처리방침';

  @override
  String get skip => '건너뛰기';

  @override
  String get barMoveCaps => '기억할 것';

  @override
  String get widgetFootPlain => '카드 다섯 장, 2분.';

  @override
  String widgetFootStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일 연속',
      one: '1일 연속',
    );
    return '$_temp0';
  }

  @override
  String get widgetFootDone => '오늘 완료';

  @override
  String get widgetStreakStart => '오늘의 다섯 장을 읽고 연속 기록을 시작하세요.';

  @override
  String get widgetFiveTitle => '오늘의 다섯 장';

  @override
  String widgetFiveRead(int n) {
    return '5장 중 $n장 읽음';
  }

  @override
  String get widgetFiveDone => '다섯 장 모두 읽음';

  @override
  String get widgetFiveWaiting => '새로운 다섯 장이 기다려요';

  @override
  String get widgetShelfTitle => '탐색';

  @override
  String get widgetShelfFrom => '탐색에서';

  @override
  String get dayStreakCaps => '일 연속';

  @override
  String sourceLabel(String source) {
    return '출처 · $source';
  }

  @override
  String sourceLabelKind(String kind, String source) {
    return '$kind · $source';
  }

  @override
  String deeperFootLabel(String source) {
    return '더 깊이. 출처: $source';
  }

  @override
  String get sourceKindPaper => '연구';

  @override
  String get sourceKindBook => '책';

  @override
  String get sourceKindInstitution => '기관';

  @override
  String get sourceKindDocument => '원문 자료';

  @override
  String get sourceKindData => '데이터';

  @override
  String get sourceKindReference => '참고 문헌';

  @override
  String get sourceKindNews => '신문';

  @override
  String get sourceKindCompany => '기업 자료';

  @override
  String get sourceKindStandard => '표준';

  @override
  String get sourceKindArithmetic => '계산';

  @override
  String get plusIsActive => 'ASTUTE+ 활성화됨';

  @override
  String tryFreeThen(int days, String price, String suffix) {
    return '$days일 무료 체험 후 $price$suffix';
  }

  @override
  String subscribeFor(String price, String suffix) {
    return '$price$suffix에 구독하기';
  }

  @override
  String get paywallRecordTitle => '진짜 얼마나 아는지 확인하세요.';

  @override
  String get paywallRecordMark => '진짜';

  @override
  String get paywallRecordLine => '얼마나 확신하고 얼마나 맞히는지, 매주.';

  @override
  String paywallRecordOver(int sure, int right) {
    return '확신은 $sure%, 정답은 $right%. 차이가 줄어드는지 Astute+가 보여 줘요.';
  }

  @override
  String paywallRecordUnder(int sure, int right) {
    return '확신은 $sure%, 정답은 $right%. 생각보다 많이 알고 있어요.';
  }

  @override
  String paywallRecordEven(int sure, int right) {
    return '확신은 $sure%, 정답은 $right%. 거의 같아요. 계속 그런지 Astute+가 보여 줘요.';
  }

  @override
  String get paywallOutcomeTitle => '누구에게도 속지 않는 사람이 되세요.';

  @override
  String get paywallOutcomeMark => '속지 않는';

  @override
  String get paywallOutcomeLine => '당신을 위한 다섯 장. 틀린 카드는 다시 나와요.';

  @override
  String get paywallFiveTitle => '다섯 장 모두, 당신의 것.';

  @override
  String get paywallFiveMark => '당신의 것.';

  @override
  String get paywallReadTitle => '읽은 것을, 하루하루.';

  @override
  String get paywallReadMark => '하루하루.';

  @override
  String get paywallReadLine => '무료는 최근 7일. Astute+는 모두.';

  @override
  String get perkGapTitle => '차이를, 매주';

  @override
  String get perkGapLine => '당신의 여정을 매주: 얼마나 확신했나, 얼마나 맞았나, 그리고 계속 놓치는 수.';

  @override
  String get perkOwnFiveTitle => '다섯 장 모두, 당신에게 맞춰';

  @override
  String get perkOwnFiveLine => '매일 당신의 수준으로, 틀린 카드는 다시 옵니다.';

  @override
  String get perkReadTitle => '읽은 모든 날';

  @override
  String get perkReadLine => '최근의 날들을 각각 카드 다섯 장과 함께 다시 열어 볼 수 있어요.';

  @override
  String get perkAskTitle => '모든 카드를 AI가 한국어로 설명';

  @override
  String get perkAskLine => '그다음 새로운 문제로 시험해 봐요.';

  @override
  String get perkCoachTitle => '매주, 나에 대한 노트';

  @override
  String get perkCoachLine => '요청하면 AI가 써 줘요. 어디서 틀리는지, 뭘 연습할지.';

  @override
  String get threeTitle => '오늘의 3문제';

  @override
  String threeStep(int n, int total) {
    return '$n / $total';
  }

  @override
  String get threeSame => '오늘은 모두 같은 3문제. 약 1분.';

  @override
  String threeYouSaid(String guess) {
    return '내 답: $guess.';
  }

  @override
  String threePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n점',
      zero: '점수 없음',
    );
    return '$_temp0';
  }

  @override
  String get threeNext => '다음';

  @override
  String get threeSeeScore => '점수 보기';

  @override
  String get threeDone => '오늘의 3문제 · 완료';

  @override
  String get threeYou => '나';

  @override
  String whyMissing(String move) {
    return '자주 놓치는 생각법: $move';
  }

  @override
  String whyMoveAgain(String move) {
    return '$move, 새로운 사례로 다시';
  }

  @override
  String get whyAgain => '다시 한번 보기 위해';

  @override
  String whyGoal(String goal) {
    return '당신의 목표를 위해: $goal';
  }

  @override
  String whyLiked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '좋아한 카드 $n장과 비슷해요',
    );
    return '$_temp0';
  }

  @override
  String whyHard(String subject) {
    return '어려운 카드: $subject에 강하니까요';
  }

  @override
  String whyLevel(String subject) {
    return '$subject에서 당신의 수준에 맞게';
  }

  @override
  String whyGentle(String subject) {
    return '$subject에 쉽게 들어가는 길';
  }

  @override
  String whyYourSubject(String subject) {
    return '당신의 주제, $subject에서';
  }

  @override
  String get whyRandom => '당신의 주제에서 무작위로';

  @override
  String get whyTitle => '이 카드인 이유';

  @override
  String whyTrains(String move) {
    return '훈련하는 생각법: $move';
  }

  @override
  String whyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '지금까지 $n번 만났어요.',
    );
    return '$_temp0';
  }

  @override
  String whyRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n번 맞혔어요.',
      zero: '아직 맞힌 적 없어요.',
    );
    return '$_temp0';
  }

  @override
  String whyLevelRow(String subject) {
    return '$subject 수준';
  }

  @override
  String whyLevelWord(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'starting': '시작 단계',
      'some': '성장 중',
      'strong': '강함',
      'other': '성장 중',
    });
    return '$_temp0';
  }

  @override
  String get whyLastMetRow => '이 생각법을 마지막으로 만난 때';

  @override
  String whyDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일 전',
      one: '어제',
      zero: '오늘',
    );
    return '$_temp0';
  }

  @override
  String get whyGoalRow => '당신의 목표';

  @override
  String get whyLikedRow => '좋아한 비슷한 카드';

  @override
  String get whyRandomLine => '무료 플랜에서는 매일의 일부가 고른 주제에서 무작위로 나와요.';

  @override
  String get whyPlusLine =>
      'Astute+에서는 다섯 장 모두 당신을 위해 골라요: 수준에 맞게, 취향에 맞게, 놓친 생각법은 다시 나와요.';

  @override
  String get whyMakeMine => '다섯 장 모두 내 것으로';

  @override
  String get whyMore => '이런 카드 더 보기';

  @override
  String get whyMoreDone => '이런 카드를 더 보여드릴게요';

  @override
  String get whyLess => '덜 보기';

  @override
  String get whyTune => '구성 조정하기';

  @override
  String get searchTry => '이건 어때요';

  @override
  String get searchByNeed => '필요에 따라';

  @override
  String get searchByKind => '종류별로';

  @override
  String kindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'play': '플레이',
      'quiz': '퀴즈',
      'estimate': '어림하기',
      'debate': '토론',
      'quick': '빠른 읽기',
      'other': '카드',
    });
    return '$_temp0';
  }

  @override
  String kindCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n장');
    return '$_temp0';
  }

  @override
  String get areaUsefulFor => '도움이 되는 곳';

  @override
  String areaPaths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '코스 $n개 · 각 10장',
    );
    return '$_temp0';
  }

  @override
  String get areaMoves => '여기서 훈련하는 생각법';

  @override
  String get areaMoreCards => '관련 카드 더 보기';

  @override
  String get pathKicker => '코스';

  @override
  String pathMeta(String subject, int n, int minutes) {
    return '$subject · $n장 · 약 $minutes분';
  }

  @override
  String pathPartOf(int part, int parts) {
    return '레벨 $part/$parts';
  }

  @override
  String pathTrains(String moves) {
    return '훈련: $moves';
  }

  @override
  String pathReadOf(int n, int total) {
    return '$total장 중 $n장 읽음';
  }

  @override
  String get pathFreeTag => '무료';

  @override
  String get pathStart => '코스 시작하기';

  @override
  String pathContinueAt(int n) {
    return '이어서 · $n번째 카드';
  }

  @override
  String get pathContinue => '이어서';

  @override
  String get notesTitle => '메모';

  @override
  String get noteYours => '내 메모';

  @override
  String get noteAdd => '메모 추가';

  @override
  String get noteEdit => '편집';

  @override
  String get noteSave => '저장';

  @override
  String get noteDelete => '메모 삭제';

  @override
  String get noteHint => '이 카드에서 기억하고 싶은 것은?';

  @override
  String get notesEmpty => '아직 메모가 없어요. 저장한 카드를 열고 기억하고 싶은 것을 적어 보세요.';

  @override
  String get pathUnlock => '모든 코스 열기';

  @override
  String get pathFreeLine => '모든 코스의 처음 두 장은 무료예요.';

  @override
  String pathNextPart(int n) {
    return '레벨 $n: 더 깊이';
  }

  @override
  String pathDeeperLine(int n) {
    return '같은 주제의 카드 $n장 더, 더 어렵게.';
  }

  @override
  String get pathAgain => '다시 읽기';

  @override
  String get subjectKicker => '주제';

  @override
  String subjectReadOf(int n, int total) {
    return '$total장 중 $n장 읽음';
  }

  @override
  String subjectRight(int right, int answered) {
    return '$answered번 답해 $right번 정답';
  }

  @override
  String subjectToNext(int n, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '레벨 $level까지 정답 $n개',
    );
    return '$_temp0';
  }

  @override
  String get subjectLevel => '레벨';

  @override
  String subjectInside(String subject) {
    return '$subject 안에서';
  }

  @override
  String get journeySubjectsTap => '주제를 누르면 그 주제의 페이지가 열려요.';

  @override
  String moveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': '기저율',
      'survivorship': '생존자 편향',
      'regression': '평균 회귀',
      'confirmation': '확증 편향',
      'anchoring': '앵커링',
      'sampling': '표본',
      'confounding': '교란 변수',
      'counterfactual': '무엇과 비교해서',
      'multipleComparisons': '다중 비교',
      'availability': '가용성',
      'sunkCost': '매몰 비용',
      'conjunction': '결합 오류',
      'conditional': '조건부 확률',
      'independence': '독립성',
      'coincidence': '우연의 일치',
      'exponential': '기하급수적 성장',
      'reflection': '빠른 답',
      'simpson': '합계의 함정',
      'estimation': '어림하기',
      'computation': '직접 계산하기',
      'other': '생각법',
    });
    return '$_temp0';
  }

  @override
  String moveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': '검사의 정확도가 당신에게 해당할 확률은 아니다',
      'survivorship': '가진 데이터는 살아남은 데이터다',
      'regression': '극단은 저절로 평균으로 돌아온다',
      'confirmation': '“예”를 찾는 것은 검증이 아니다',
      'anchoring': '처음 들은 숫자가 뒤의 모든 숫자를 움직인다',
      'sampling': '누가 표본에 들어가느냐가 말할 수 있는 것을 정한다',
      'confounding': '다른 무언가가 둘 다의 원인일 수 있다',
      'counterfactual': '비교 대상 없는 변화는 아무 말도 하지 않는다',
      'multipleComparisons': '충분히 많이 시험하면 하나는 통과한다',
      'availability': '떠올리기 쉽다고 흔한 것은 아니다',
      'sunkCost': '쓴 것은 쓴 것: 남은 것만 결정할 수 있다',
      'conjunction': '세부가 이야기를 더 그럴듯하게, 덜 가능하게 만든다',
      'conditional': '알게 된 것이 확률을 바꾼다',
      'independence': '우연에는 기억이 없다',
      'coincidence': '시도가 많으면 드문 일도 흔하다',
      'exponential': '두 배씩 느는 것을 직감하는 사람은 없다',
      'reflection': '먼저 떠오른 답이 확인해야 할 답이다',
      'simpson': '전체는 어느 부분과도 다른 쪽으로 기울 수 있다',
      'estimation': '답할 수 없는 것을 어림할 수 있는 것으로 나눈다',
      'computation': '끝까지 풀 수 있는 문제',
      'other': '생각법',
    });
    return '$_temp0';
  }

  @override
  String get threeSend => '보내기';

  @override
  String get threeWhy => '이유 보기';

  @override
  String threeYesterday(int score) {
    return '어제의 3문제: $score / 300.';
  }

  @override
  String get fiveTitle => '오늘의 챌린지';

  @override
  String get fiveSame => '오늘은 모두 같은 5문제. 약 2분.';

  @override
  String get fiveDone => '오늘의 챌린지 · 완료';

  @override
  String dailyOf(int max) {
    return '/ $max';
  }

  @override
  String dailyPickRight(String answer) {
    return '정답: $answer';
  }

  @override
  String dailyPickWrong(String answer) {
    return '아쉬워요. 정답: $answer';
  }

  @override
  String dailyYourPick(String answer) {
    return '내 답: $answer';
  }

  @override
  String dailyBetter(int pct, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오늘 참여한 $n명 중 $pct%보다 잘했어요.',
    );
    return '$_temp0';
  }

  @override
  String dailyPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오늘 지금까지 $n명이 참여했어요.',
    );
    return '$_temp0';
  }

  @override
  String dailyFirst(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오늘 처음 푼 $n명 중 한 명이에요. 아직 비교하기엔 인원이 적어요.',
      one: '오늘 첫 번째로 풀었어요. 아직 비교하기엔 인원이 적어요.',
    );
    return '$_temp0';
  }

  @override
  String get dailyCounting => '오늘 참여자를 세는 중…';

  @override
  String dailyAverage(int right, int total, String avg) {
    return '$total문제 중 $right문제를 맞혔어요. 이 문제들에서 독자는 평균 $avg문제를 맞혀요.';
  }

  @override
  String get dailyUncounted => '지금은 오늘 참여자를 셀 수 없어요.';

  @override
  String get dailyEach => '문제별로';

  @override
  String dailyItemRight(int pct) {
    return '오늘 참여자의 $pct%가 맞혔어요';
  }

  @override
  String dailyItemGuess(String guess) {
    return '오늘의 평균 추정: $guess';
  }

  @override
  String get dailyItemFew => '아직 비교할 만큼 답이 모이지 않았어요';

  @override
  String fiveYesterday(int score) {
    return '어제의 5문제: $score / 500.';
  }

  @override
  String fiveShareHead(String date) {
    return 'Astute · 오늘의 챌린지 · $date';
  }

  @override
  String fiveChallengeLine(int right) {
    return 'Astute 오늘의 5문제에서 $right개 맞혔어. 나를 이길 수 있어?';
  }

  @override
  String get fiveChallengeAll => 'Astute 오늘의 5문제를 다 맞혔어. 너도 할 수 있어?';

  @override
  String get fiveChallengeInvite => 'Astute 오늘의 챌린지. 몇 개나 맞힐 수 있어?';

  @override
  String threeShareHeadIn(String subject, String date) {
    return 'Astute · 오늘의 3문제 · $subject · $date';
  }

  @override
  String dailyShareScore(int score, int max, int day) {
    return '$score / $max · $day일째';
  }

  @override
  String dailyShareScoreAlone(int score, int max) {
    return '$score / $max';
  }

  @override
  String get skillsTitle => '배우고 싶은 것';

  @override
  String get skillsTitleMark => '배우고';

  @override
  String get skillsLine => '답할 때마다 점수가 움직여요. 고른 것을 훈련하는 카드에는 그 표시가 붙어요.';

  @override
  String get skillsDone => '완료';

  @override
  String get skillsFocus => '집중';

  @override
  String get skillMarkKicker => '이 카드가 훈련하는 것';

  @override
  String skillMarkLabel(String skill) {
    return '$skill 훈련';
  }

  @override
  String get skillMarkBody => '집중하기로 한 스킬 중 하나예요. 이런 카드에 답할 때마다 그 점수가 움직여요.';

  @override
  String get skillMarkOpen => '이 스킬 보기';

  @override
  String get trainingTitle => '내 훈련';

  @override
  String get trainingLine => '답할 때마다 점수가 움직여요. 어려운 카드를 맞히면 가장 크게 올라요. 상한은 없어요.';

  @override
  String get trainingOthers => '나머지';

  @override
  String get trainingEmpty =>
      '더 잘하고 싶은 것을 골라요. 그걸 훈련하는 카드에 답할 때마다 점수가 움직이고, 카드에는 그 표시가 붙어요.';

  @override
  String get trainingPick => '스킬 고르기';

  @override
  String trainingMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '외 $n개',
      one: '외 1개',
    );
    return '$_temp0';
  }

  @override
  String get aimTitle => '어디에서 더 날카로워지고 싶나요?';

  @override
  String get aimLine => '하나를 고르세요. 매일 그것을 위한 카드가 있고, 언제든 바꿀 수 있어요.';

  @override
  String aimWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '이번 주 이것을 위한 카드 $n장',
      zero: '이번 주 이것을 위한 카드 없음',
    );
    return '$_temp0';
  }

  @override
  String answersRightOf(int right, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$n개 중 $right개 정답',
    );
    return '$_temp0';
  }

  @override
  String get aimOpen => '이 목표를 위한 모든 것';

  @override
  String get aimPlus => 'Astute+로: 이 주제의 모든 코스와, 어디서 틀리는지 알려 주는 주간 노트.';

  @override
  String get aimNone => '어디에서 더 날카로워지고 싶은지 고르세요. 매일 그것을 위한 카드가 있어요.';

  @override
  String get aimPick => '목표 고르기';

  @override
  String get strengthsTitle => '내가 강한 곳';

  @override
  String get strengthsLine => '고른 것이 아니라 답에서 읽었어요: 어디서 가장 잘 맞히고, 어디서 틀리는지.';

  @override
  String strengthsFew(String skills) {
    return '아직 답이 적어요: $skills';
  }

  @override
  String strengthsPractice(String skill) {
    return '$skill 연습하기';
  }

  @override
  String get strengthsBest => '나의 강점';

  @override
  String get strengthsWeak => '가장 자주 틀리는 곳';

  @override
  String get strengthsLocked => '가장 자주 틀리는 곳과 나머지는 Astute+에서.';

  @override
  String get strengthsEmpty => '몇 번만 더 답하면 여기에서 강점을 볼 수 있어요.';

  @override
  String get readTitle => '이미 날카로운 곳';

  @override
  String get readBlind => '나의 사각지대';

  @override
  String get readLocked => '사각지대를 위한 카드 다섯 장과 전체 프로필은 Astute+에서.';

  @override
  String get readEmpty => '몇 번만 더 답하면 여기에서 날카로운 곳과 그렇지 않은 곳을 볼 수 있어요.';

  @override
  String get readNoAim => '위에서 어디에서 더 날카로워지고 싶은지 고르세요. 답을 보면 이미 날카로운 곳이 드러나요.';

  @override
  String get readLine => '이 목표에 필요한 스킬을 당신의 답에서 읽었어요. 날카로운 곳과 사각지대.';

  @override
  String get readOthers => '프로필의 나머지';

  @override
  String get focusTitle => '이번 주 집중';

  @override
  String get focusFromGoal => '목표에 맞춰 골랐어요. 매주 다른 스킬이에요.';

  @override
  String get focusFromMisses => '당신의 답을 보고 골랐어요. 가장 자주 틀리는 곳이에요.';

  @override
  String get focusLine => '이것을 훈련하는 카드에는 표시가 붙어요. 일요일에 한 주 결과를 볼 수 있어요.';

  @override
  String focusLast(String skill) {
    return '지난주: $skill';
  }

  @override
  String focusNext(String skill) {
    return '월요일부터: $skill';
  }

  @override
  String get focusResult => '한 주 결과';

  @override
  String get focusPlus => 'Astute+에서는 당신의 답이 집중할 곳을 골라요. 가장 자주 틀리는 곳이에요.';

  @override
  String get focusMarkBody =>
      '이번 주에는 이 스킬을 훈련해요. 이 스킬을 훈련하는 카드에는 이 표시가 붙어요. 일요일에 결과를 볼 수 있어요.';

  @override
  String focusShelf(String skill) {
    return '이번 주 집중: $skill';
  }

  @override
  String get focusShelfLine => '이것을 훈련하는, 아직 읽지 않은 카드.';

  @override
  String get focusOpen => '나의 한 주';

  @override
  String get scoreTitle => 'Astute 점수';

  @override
  String scoreWeek(String n) {
    return '이번 주 $n';
  }

  @override
  String get scoreStart => '첫 답변부터 시작돼요.';

  @override
  String scoreMoveLabel(String name, String n) {
    return '$name: 이 답변으로 $n';
  }

  @override
  String scoreAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '답변 $n개 기준',
      one: '답변 1개 기준',
    );
    return '$_temp0';
  }

  @override
  String get videoKicker => '영상';

  @override
  String get videoPlay => '재생';

  @override
  String get videoPause => '일시정지';

  @override
  String get videoWatchAgain => '다시 보기';

  @override
  String get videoOffline => '영상을 보려면 인터넷 연결이 필요해요. 눌러서 다시 시도하세요.';

  @override
  String get skillsRowTitle => '배우고 싶은 것';

  @override
  String skillName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': '비판적 사고',
      'decisions': '더 나은 결정',
      'money': '돈과 저축',
      'numbers': '숫자와 통계',
      'talk': '소통',
      'persuade': '설득',
      'people': '사람 이해하기',
      'fakes': '가짜 가려내기',
      'science': '과학자처럼 생각하기',
      'focus': '집중력',
      'lead': '리더십',
      'culture': '일반 상식',
      'other': '$key',
    });
    return '$_temp0';
  }

  @override
  String skillLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': '건전한 논증과 속이는 논증을 가려낸다.',
      'decisions': '감이 아니라 위험과 확률로 고른다.',
      'money': '가격, 이자, 할인: 돈이 어디로 가는지.',
      'numbers': '속지 않고 퍼센트와 그래프를 읽는다.',
      'talk': '말로도 글로도 이해받는다.',
      'persuade': '설득하고, 설득당할 때를 알아챈다.',
      'people': '사람들이 왜 그렇게 하는지.',
      'fakes': '가짜 뉴스, 조작된 사진, 부풀린 연구를 알아본다.',
      'science': '믿기 전에 생각을 시험한다.',
      'focus': '중요한 곳에 더 오래 집중한다.',
      'lead': '팀을 이끌고 모두를 위해 결정한다.',
      'culture': '역사, 과학, 예술: 모두가 인용하는 것들.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get perkFiveShort => '당신의 수준으로. 틀린 카드는 다시 나와요.';

  @override
  String get perkShelvesTitle => '15분에 읽는 책과 모든 코스';

  @override
  String get perkShelvesLine => '모두 열려 있어요. 책은 들을 수도 있어요.';

  @override
  String get perkGapShort => '얼마나 확신하는지와 얼마나 맞히는지.';

  @override
  String get perkReadShort => '원할 때 언제든 다시 열어요.';

  @override
  String get trialToday => '오늘 · Astute+ 전체를 무료로';

  @override
  String trialReminder(int day) {
    return '$day일째 · 미리 알려드려요';
  }

  @override
  String trialCharge(int day, String price, String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {'year': '연', 'other': '월'});
    return '$day일째 · $_temp0 $price, 해지할 때까지 자동 갱신';
  }

  @override
  String chargedTodayRenews(String price, String suffix) {
    return '오늘 청구 금액: $price$suffix. 해지할 때까지 자동으로 갱신돼요';
  }

  @override
  String renewsAfterFree(int days, String price, String suffix) {
    return '$days일 무료, 이후 $price$suffix. 해지할 때까지 자동으로 갱신돼요';
  }

  @override
  String cancelHow(String where) {
    return '$where에서 언제든 해지할 수 있어요. 갱신 24시간 전까지 해지하세요.';
  }

  @override
  String get cancelWhereIos => '설정 › 내 이름 › 구독';

  @override
  String get cancelWhereAndroid => 'Google Play › 결제 및 정기 결제 › 정기 결제';

  @override
  String storeAsking(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'App Store에서 가격을 불러오는 중…',
      'other': 'Google Play에서 가격을 불러오는 중…',
    });
    return '$_temp0';
  }

  @override
  String storeUnreachable(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'App Store에 연결할 수 없어요',
      'other': 'Google Play에 연결할 수 없어요',
    });
    return '$_temp0';
  }

  @override
  String get storeUnreachableLine =>
      '가격과 무료 체험은 스토어에서 받아와요. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get tryAgain => '다시 시도';

  @override
  String get purchasePending => '승인을 기다리고 있어요. 결제가 완료되면 바로 Astute+가 열려요.';

  @override
  String get oneMoment => '잠시만요…';

  @override
  String get purchaseConfirming => '결제를 확인하고 있어요…';

  @override
  String get purchaseConfirmingSlow =>
      '평소보다 오래 걸리고 있어요. 결제는 안전해요. Astute+는 자동으로 열려요.';

  @override
  String get closeLabel => '닫기';

  @override
  String get thatDidNotGoThrough => '처리되지 않았어요.';

  @override
  String get plusIsBack => 'Astute+가 돌아왔어요.';

  @override
  String get nothingToRestore => '이 계정에 복원할 것이 없어요.';

  @override
  String get planYearly => '연간';

  @override
  String get planMonthly => '월간';

  @override
  String get perYearShort => '/년';

  @override
  String get perMonthShort => '/월';

  @override
  String get perYear => '/년';

  @override
  String aMonth(String price) {
    return '월 $price';
  }

  @override
  String savePercent(int n) {
    return '$n% 절약';
  }

  @override
  String get perMonth => '/월';

  @override
  String get billedMonthly => '매월 청구';

  @override
  String get cancelTheTrial => '체험 취소';

  @override
  String get cancelAnyTime => '언제든 취소 가능';

  @override
  String get restorePurchases => '구매 복원';

  @override
  String get termsOfUse => '이용약관';

  @override
  String get privacyPolicy => '개인정보 처리방침';

  @override
  String planPrice(String label, String price, String per) {
    return '$label, $price $per';
  }

  @override
  String get pickASideNoRightAnswer => '한쪽을 고르세요. 정답은 없습니다.';

  @override
  String get estimateCloseEnough => '추정하세요. 가까우면 정답입니다.';

  @override
  String get tapToReveal => '탭하여 보기';

  @override
  String get verdictRight => '정답이에요.';

  @override
  String get verdictClose => '충분히 가까워요.';

  @override
  String get verdictWrong => '아쉬워요.';

  @override
  String verdictSure(int pct) {
    return '$pct% 확신했어요.';
  }

  @override
  String verdictYouSaid(String given) {
    return '내 답: $given';
  }

  @override
  String verdictYouSaidSure(String given, int pct) {
    return '내 답: $given (확신 $pct%)';
  }

  @override
  String verdictRightIs(String answer) {
    return '정답: $answer';
  }

  @override
  String verdictRightWithin(String answer, String low, String high) {
    return '정답: $answer ($low~$high까지 인정)';
  }

  @override
  String get giveMeANudge => '힌트 주세요';

  @override
  String get beingRightMattersLess => '맞히는 것보다 얼마나 자주 맞히는지 아는 것이 더 중요합니다.';

  @override
  String get writeItBeforeTheirs => '상대의 답을 읽기 전에 적으세요.';

  @override
  String get youAnsweredThisOne => '이미 답한 문제예요.';

  @override
  String get reviewGotIt => '맞혔어요';

  @override
  String get reviewNotThisTime => '이번엔 아니에요';

  @override
  String get reviewSkipped => '이 문제는 건너뛰었어요';

  @override
  String get reviewYourSide => '내 입장';

  @override
  String get reviewYourAnswer => '내 답';

  @override
  String get reviewTapForWhy => '답을 누르면 이유를 볼 수 있어요.';

  @override
  String reviewYouSaid(String answer) {
    return '내 답: $answer';
  }

  @override
  String difficultyLabel(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'easy': '쉬움',
      'medium': '보통',
      'hard': '어려움',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String commitBeforeYouTurn(String difficulty) {
    return '$difficulty · 뒤집기 전에 답을 정하세요.';
  }

  @override
  String get yourAnswer => '내 답';

  @override
  String get checkMyAnswer => '답 확인';

  @override
  String get howSureAreYou => '얼마나 확신하나요?';

  @override
  String percentSure(int n) {
    return '확신 $n퍼센트';
  }

  @override
  String get inOneLineWhy => '한 줄로 — 왜?';

  @override
  String get because => '왜냐하면…';

  @override
  String get nowShowMeTheOtherSide => '이제 반대편 보기';

  @override
  String get skipShowMeAnyway => '건너뛰기 — 그래도 보기';

  @override
  String get youTookCaps => '내 선택';

  @override
  String get putSimplyCaps => '쉽게 말하면';

  @override
  String get explainLikeImThree => '아이에게 설명하듯';

  @override
  String get whatTheOtherSideSaysCaps => '반대편의 주장';

  @override
  String get whatTheOtherSideSays => '반대편의 주장';

  @override
  String theTrap(String trap) {
    return '함정: $trap';
  }

  @override
  String youTookTheSide(String side) {
    return '고른 쪽: $side';
  }

  @override
  String atPercentSure(int n) {
    return ' (확신 $n%)';
  }

  @override
  String youGotThisOne(String sure) {
    return '이 문제는 맞혔어요$sure';
  }

  @override
  String youSaidAnswer(String answer, String sure) {
    return '내 답: $answer$sure';
  }

  @override
  String get swipeForTheNextOne => '밀어서 다음으로';

  @override
  String get musicSound => '음악 카드 소리';

  @override
  String get musicSoundIsOff => '음악 카드 소리가 꺼져 있어요.';

  @override
  String get musicSoundTurnOn => '켜기';

  @override
  String get thatWasTheOnlyOne => '마지막 한 장이었어요';

  @override
  String get lastOne => '마지막 장';

  @override
  String deckEndTitle(String word) {
    return '$word장, 이게 전부예요.';
  }

  @override
  String get deckEndAgain => '처음부터 다시';

  @override
  String indexOfN(int i, int n) {
    return '$i/$n';
  }

  @override
  String get couldNotRenderCard => '카드를 그릴 수 없어요.';

  @override
  String get textCopiedInstead => '대신 텍스트를 복사했어요.';

  @override
  String get copiedToClipboard => '클립보드에 복사했어요.';

  @override
  String get rendering => '그리는 중…';

  @override
  String get theSourceGoesWithIt => '출처도 함께';

  @override
  String get shareMyDay => '공유';

  @override
  String climbedTo(String rung) {
    return '오늘 $rung 단계에 올랐어요';
  }

  @override
  String rightOfAsked(int right, int asked) {
    return '$asked문제 중 $right문제 정답';
  }

  @override
  String saidSure(int sure) {
    return '확신 $sure%';
  }

  @override
  String cardsCameBack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '며칠 전에 답한 카드 $n장이 돌아왔어요. 아직 기억하는지 확인해 보세요',
    );
    return '$_temp0';
  }

  @override
  String get cameBack => '아직 기억나요?';

  @override
  String get holdACardYouLike => '마음에 들면 길게 누르기';

  @override
  String likedToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오늘 $n장 좋아요',
    );
    return '$_temp0';
  }

  @override
  String get liked => '좋아요';

  @override
  String likedN(int n) {
    return '좋아요 · $n';
  }

  @override
  String get nothingLikedYet => '아직 좋아요한 카드가 없어요';

  @override
  String get likeThisPill => '이 카드 좋아요';

  @override
  String get removeFromLiked => '좋아요 취소';

  @override
  String get removedFromLiked => '좋아요를 취소했어요.';

  @override
  String get lessLikeThis => '이런 카드는 줄이기';

  @override
  String get whatYouLikedLandsHere => '다시 읽고 싶은 카드';

  @override
  String get holdToLikeLandsHere =>
      '마음에 드는 카드를 길게 누르면 여기에 모이고, 앱이 비슷한 카드를 더 보여줘요.';

  @override
  String get tapTheBookmarkLandsHere =>
      '카드의 북마크를 누르면 여기에 모여요 — 생각을 바꾼 카드를 간직하세요.';

  @override
  String get nudgeTitle => '오늘의 다섯 장이 준비됐어요';

  @override
  String get nudgeEveningTitle => '오늘의 다섯 장, 아직 늦지 않았어요';

  @override
  String get nudgeBookTitle => '이번 주 무료';

  @override
  String nudgeBookBody(String title, String author, int minutes) {
    return '$author의 『$title』 핵심 아이디어를 $minutes분에.';
  }

  @override
  String get nudgeFreezeTitle => '프리즈가 버티고 있어요';

  @override
  String nudgeFreezeBody(String question) {
    return '어제는 보호됐어요. 오늘: $question';
  }

  @override
  String get nudgeSureTitle => '이건 확신했었죠';

  @override
  String nudgeSureBody(String question, int sure) {
    return '$question — $sure%라고 했어요.';
  }

  @override
  String nudgeTwoWeeksTitle(int read) {
    return '2주 전엔 $read장을 읽었어요';
  }

  @override
  String nudgeTwoWeeksBody(int gap, String question) {
    return '확신이 $gap점 어긋나 있었어요. 오늘: $question';
  }

  @override
  String nudgeTwoWeeksBodyNoGap(int answered, String question) {
    return '지금까지 $answered문제 답함. 오늘: $question';
  }

  @override
  String get yourJourney => '나의 여정';

  @override
  String journeySince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '지난 방문($days일 전) 이후',
      one: '지난 방문(어제) 이후',
      zero: '지난 방문(오늘) 이후',
    );
    return '$_temp0';
  }

  @override
  String journeySinceMark(String n) {
    return '지난 방문 이후 $n';
  }

  @override
  String get thePath => '길';

  @override
  String get youAreHere => '현재 위치';

  @override
  String reachedOn(String date) {
    return '$date에 도달';
  }

  @override
  String readSoFar(int n, int of) {
    return '지금까지 $of장 중 $n장';
  }

  @override
  String nRead(int n) {
    return '$n장';
  }

  @override
  String get topLevel => '최고 레벨';

  @override
  String plusNToday(int n) {
    return '오늘 +$n';
  }

  @override
  String get bySubject => '주제별';

  @override
  String get pts => '점';

  @override
  String nStillWithYou(int n) {
    return '$n장 아직 기억';
  }

  @override
  String nMoves(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '수 $n개',
    );
    return '$_temp0';
  }

  @override
  String get scoreStartsToday => '점수는 오늘의 다섯 장부터 시작해요.';

  @override
  String get anonymousUsage => '사용 데이터';

  @override
  String get anonymousUsageLine =>
      '앱이 어떻게 쓰이는지(읽고, 담고, 말한 카드와 잘 안 된 점)를 보냅니다. 다음 카드를 더 좋게 만들기 위해서입니다. 이름도 이메일도, 적은 내용도 보내지 않습니다.';

  @override
  String get usageOn => '공유 중. 이름도, 적은 말도 포함하지 않습니다.';

  @override
  String get usageOff => '더 이상 아무것도 측정하지 않습니다.';

  @override
  String get consentTitle => 'Astute를 더 좋게 만드는 걸 도와줄래요?';

  @override
  String get consentLine => '앱 사용 방식을 공유해요. 이름, 이메일, 쓴 내용은 보내지 않아요.';

  @override
  String get consentCardLine => '앱이 어떻게 쓰이는지 세어요. 광고는 없고, 이름은 절대 쓰지 않아요.';

  @override
  String get consentNo => '아니요, 괜찮아요';

  @override
  String get consentYes => '네, 공유할게요';

  @override
  String consentChangeLater(String profile, String setting) {
    return '$profile의 ‘$setting’에서 언제든 바꿀 수 있어요.';
  }

  @override
  String get genresTitle => '어떤 부분을?';

  @override
  String get genresLine => '장르를 탭하면 건너뜁니다. 길게 누르면 안의 작은 주제들이 바로 아래에 열립니다.';

  @override
  String get partsOfferLine =>
      '며칠 읽어 보니 카드가 어떤지 알겠죠. 주제마다 원하는 부분만 남기고 나머지는 빼세요.';

  @override
  String get partsOfferRow => '주제마다 좋아하는 부분을 골라 보세요';

  @override
  String get partsOfferChoose => '부분 고르기';

  @override
  String get partsOfferNotNow => '나중에';

  @override
  String get insideGenre => '이 안에';

  @override
  String nOfSixOn(int n, int total) {
    return '$total개 중 $n개 켜짐';
  }

  @override
  String get offInYourMix => '믹스에 없음';

  @override
  String continueGenresOn(int on, int total) {
    return '계속 · $total개 중 $on개 장르 켜짐';
  }

  @override
  String get mixRarely => '드물게';

  @override
  String get mixSometimes => '가끔';

  @override
  String get mixOften => '자주';

  @override
  String get mixALot => '많이';

  @override
  String get mixFull => '가득';

  @override
  String get forYouChip => '당신을 위한';

  @override
  String get againChip => '다시';

  @override
  String get magicLine =>
      '매일 당신을 위해 고른 다섯 장: 당신의 믹스에서, 당신의 수준으로, 틀린 카드는 다시 옵니다. 내일부터.';

  @override
  String get plusCardHeadline => '다섯 장 모두, 당신의 것으로.';

  @override
  String get plusCardLine => '당신의 믹스에서, 당신의 수준으로 매일 다섯 장. 나의 여정. 모든 기록.';

  @override
  String get archiveBeforeThisWeek => '이번 주 이전의 모든 것';

  @override
  String get weekKeptThreeOwn => '7일 연속: 내일은 다섯 장 중 세 장이 당신의 카드.';

  @override
  String get weekKeptSundayFourOwn => '7일 연속, 내일은 일요일: 다섯 장 중 네 장이 당신의 카드.';

  @override
  String get topOfTheWeek => '이번 주 인기 카드';

  @override
  String get topOfTheMonth => '이번 달 인기 카드';

  @override
  String topIn(String subject) {
    return '$subject 인기 카드';
  }

  @override
  String get topLineWeek => '지난 7일 동안 가장 많이 좋아요·보관·이야기한 카드';

  @override
  String get topLineMonth => '지난 30일 동안 가장 많이 좋아요·보관·이야기한 카드';

  @override
  String get topWeek => '주';

  @override
  String get topMonth => '월';

  @override
  String topReaders(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n명');
    return '$_temp0';
  }

  @override
  String get topPicksTitle => 'Astute의 추천';

  @override
  String get topPicksLine => '처음 읽기 좋은 카드.';

  @override
  String get readMark => '읽음';

  @override
  String get lovedSinceTheStart => '처음부터 가장 사랑받은 카드';

  @override
  String lovedIn(String subject) {
    return '$subject에서 가장 사랑받은 카드';
  }

  @override
  String get lovedLine => '독자들이 가장 많이 간직한 카드 중 아직 읽지 않은 것';

  @override
  String get forYouShelf => '당신을 위해';

  @override
  String get forYouLine => '당신의 읽기가 앞세우는 것';

  @override
  String get cardComing => '불러오는 중';

  @override
  String get cardNoSignal => '연결되지 않음';

  @override
  String get cardNoSignalLine => '다시 온라인이 되면 바로 나타나요.';

  @override
  String get exploreOffline => '오프라인 상태예요. 마지막으로 불러온 탐색 화면이에요.';

  @override
  String get askYourselfCaps => '스스로에게 물어보기';

  @override
  String get themeMyths => '깨지는 통념';

  @override
  String get themeMythsLine => '거의 모두가 믿는 것, 그리고 그것이 틀린 이유';

  @override
  String get themeParadoxes => '역설';

  @override
  String get themeParadoxesLine => '둘 다 참일 수 없을 것 같은 두 가지 참';

  @override
  String get themeNumbers => '놀라운 숫자';

  @override
  String get themeNumbersLine => '숫자가 곧 반전인 카드';

  @override
  String get themePractical => '오늘 써먹기';

  @override
  String get themePracticalLine => '오늘 밤 전에 해 보거나 대화에서 꺼내 볼 것';

  @override
  String get themeOrigins => '어디서 왔을까';

  @override
  String get themeOriginsLine => '매일 쓰는 것들의 시작';

  @override
  String get themeStories => '실화';

  @override
  String get themeStoriesLine => '실제로 일어난 일';

  @override
  String get storyHint => '탭하면 다음으로 · 길게 누르면 멈춰요';

  @override
  String get storyTapOn => '탭하면 다음으로';

  @override
  String get storyPrevious => '이전';

  @override
  String get storyClose => '이야기 닫기';

  @override
  String get storySave => '보관';

  @override
  String get storySaved => '보관됨';

  @override
  String get storyShare => '공유';

  @override
  String get storyOpenCard => '카드 열기';

  @override
  String get themeDebates => '편을 고르세요';

  @override
  String get themeDebatesLine => '정답은 없고 더 나은 논거만 있습니다';

  @override
  String get themeWorkItOut => '계산해 보기';

  @override
  String get themeWorkItOutLine => '카드가 알려 주기 전에 숫자를 맞혀 보세요';

  @override
  String get themeSeen => '눈으로 보기';

  @override
  String get themeSeenLine => '요점을 그려 보이는 카드';

  @override
  String get themeSharpest => '가장 예리한 분께';

  @override
  String get themeSharpestLine => '가장 어려운 카드';

  @override
  String get themePast0 => '고대 세계';

  @override
  String get themePast1 => '17~19세기';

  @override
  String get themePast2 => '지난 세기';

  @override
  String get themePastLine => '돌아올 때마다 다른 시대';

  @override
  String get themePlace0 => '아시아와 중동';

  @override
  String get themePlace1 => '아메리카';

  @override
  String get themePlace2 => '유럽';

  @override
  String get themePlaceLine => '돌아올 때마다 다른 지역';

  @override
  String get themeTrueOrFalse => '참일까 거짓일까?';

  @override
  String get themeTrueOrFalseLine => '뒤집기 전에 정하세요. 대부분 틀려요';

  @override
  String get themeReasoning => '오직 추론';

  @override
  String get themeReasoningLine => '외울 것 없이, 생각하는 방법만';

  @override
  String get themeIdeas => '큰 아이디어';

  @override
  String get themeIdeasLine => '사물 뒤의 이론, 한 번에 하나씩';

  @override
  String get themeCurious => '그냥 궁금해서';

  @override
  String get themeCuriousLine => '이유를 아는 즐거움으로';

  @override
  String get themeMoving => '움직이는 중';

  @override
  String get themeMovingLine => '지금 변하고 있는 것과 그 의미';

  @override
  String get themeHowItWorks => '진짜 작동 원리';

  @override
  String get themeHowItWorksLine => '매일 보는 것 뒤의 메커니즘';

  @override
  String get themePuzzles => '퍼즐';

  @override
  String get themePuzzlesLine => '펜 하나와 1분이면 푸는 수수께끼';

  @override
  String weekRecapMore(int n) {
    return 'Astute+로 이번 주 카드 $n장 더';
  }

  @override
  String get weekReviewTitle => '이번 주 복습';

  @override
  String get weekReviewLine => '이번 주 카드의 질문들이에요. 다시 답해 보세요. 그래야 기억에 남아요.';

  @override
  String get weekReviewGo => '복습하기';

  @override
  String get weekReviewNone => '이번 주에 읽은 카드는 여기서 다시 복습할 수 있어요.';

  @override
  String get plusInTheApp =>
      'Astute+는 앱에서 이용할 수 있어요. iPhone이나 Android에 Astute를 받아 무료 체험을 시작하세요.';

  @override
  String get purchaseComplete => '구매가 완료되었습니다.';

  @override
  String get trialStartedTitle => '무료 체험이 시작됐어요.';

  @override
  String get successWelcome => 'Astute+에 오신 것을 환영해요. 오늘의 카드 다섯 장이 준비됐어요.';

  @override
  String successWelcomeNamed(String name) {
    return 'Astute+에 오신 것을 환영해요, $name님. 오늘의 카드 다섯 장이 준비됐어요.';
  }

  @override
  String get successWelcomeTomorrow =>
      'Astute+에 오신 것을 환영해요. 내일의 다섯 장은 모두 당신을 위한 카드예요.';

  @override
  String successWelcomeTomorrowNamed(String name) {
    return 'Astute+에 오신 것을 환영해요, $name님. 내일의 다섯 장은 모두 당신을 위한 카드예요.';
  }

  @override
  String get successFiveCards => '하루 5장의 카드';

  @override
  String get successArchive => '전체 보관함';

  @override
  String successPlanName(String plan) {
    return 'Astute+ $plan';
  }

  @override
  String successFreeUntil(String date, String price, String suffix) {
    return '$date까지 무료, 이후 $price$suffix';
  }

  @override
  String successRenewsLine(String date, String price, String suffix) {
    return '$date에 갱신 · $price$suffix';
  }

  @override
  String get successReceipt => '영수증';

  @override
  String get letsStart => '시작하기';

  @override
  String successFootFirstCharge(String date) {
    return '첫 결제 $date · 언제든 해지 가능';
  }

  @override
  String successFootRenews(String date) {
    return '$date에 갱신 · 언제든 해지 가능';
  }

  @override
  String get tryToday => '오늘 해 보기';

  @override
  String minutesShort(int n) {
    return '$n분';
  }

  @override
  String get sideOr => '또는';

  @override
  String get nextStep => '다음 단계';

  @override
  String get showAllSteps => '모두 보기';

  @override
  String get revealSeePicture => '그림 보기';

  @override
  String get revealPlayScene => '직접 해 보기';

  @override
  String get revealBackToAnswer => '답으로 돌아가기';

  @override
  String get revealShowWorking => '풀이 보기';

  @override
  String get sceneLockIn => '확정';

  @override
  String get placeItDrag => '자를 따라 끌어 보세요.';

  @override
  String get placeItHappy => '이대로 할까요?';

  @override
  String get placeItEstimate => '내 추정치';

  @override
  String get placeItNotSet => '아직 없음';

  @override
  String get placeItLock => '내 추정치 확정';

  @override
  String get sceneYou => '나';

  @override
  String get sceneTruth => '정답';

  @override
  String get sceneTryAgain => '다시 하기';

  @override
  String get sceneDrawHint => '손가락으로 예상을 그려 보세요';

  @override
  String get sceneHoldHint => '길게 누르기';

  @override
  String get sceneSwipeHint => '밀거나 누르기';

  @override
  String get sceneCluesHint => '지금 고르거나 다음 단서를 펼치세요';

  @override
  String get sceneNextClue => '다음 단서';

  @override
  String get sceneTranslateHint => '표시된 문구를 누르세요';

  @override
  String get sceneTrickHint => '속이는 부분을 누르세요';

  @override
  String get sceneWhyHint => '계속 눌러 뿌리까지';

  @override
  String get sceneTapToPick => '골라서 누르기';

  @override
  String get sceneShowMe => '보여 줘';

  @override
  String get sceneYourGuess => '내 예상';

  @override
  String sceneNOfM(int n, int m) {
    return '$m개 중 $n개';
  }

  @override
  String get reportProblem => '문제 신고';

  @override
  String get reportedThanks => '신고했어요. 고마워요.';

  @override
  String get reportTitle => '이 카드의 어떤 점이 잘못됐나요?';

  @override
  String get reportLead => '모든 신고를 출처와 대조해 확인하고 카드를 고쳐요.';

  @override
  String get reportFact => '사실이 틀렸어요';

  @override
  String get reportAnswer => '정답으로 표시된 답이 틀렸어요';

  @override
  String get reportSource => '출처가 뒷받침하지 않아요';

  @override
  String get reportUnclear => '헷갈려요';

  @override
  String get reportTypo => '오타나 깨진 줄';

  @override
  String get reportOther => '기타';

  @override
  String get reportNoteHint => '확인에 도움이 될 내용 (선택)';

  @override
  String get reportSend => '보내기';

  @override
  String get reportSentToast => '고마워요. 확인할게요.';

  @override
  String get journeyPointsOff => '점 어긋남';

  @override
  String journeyOffNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '확신을 말하며 $n번 더 답하면 측정돼요.',
    );
    return '$_temp0';
  }

  @override
  String get journeyYourScore => '내 점수';

  @override
  String journeyPointsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '점');
    return '$_temp0';
  }

  @override
  String journeyGainedIn(String n) {
    return '4주 동안 +$n';
  }

  @override
  String journeyWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '이번 주에는 지금까지 $n점을 얻었어요.',
    );
    return '$_temp0';
  }

  @override
  String journeyWeekOf(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$date 주에는 $n점을 얻었어요.',
    );
    return '$_temp0';
  }

  @override
  String journeyCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n장',
      one: '1장',
    );
    return '$_temp0';
  }

  @override
  String journeyScoreCaption(String date) {
    return '$date부터 매주 마지막 날의 점수예요. 점을 탭하면 그 주를 볼 수 있어요.';
  }

  @override
  String journeyLevelOf(int n, int of) {
    return '레벨 $n / $of';
  }

  @override
  String journeyStepFrom(String what, String rung) {
    return '$what 더\n$rung까지';
  }

  @override
  String journeyToGoCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n장',
      one: '1장',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '답 $n개',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '확신을 말한 답 $n개',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '유지한 카드 $n장',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n점');
    return '$_temp0';
  }

  @override
  String get journeyWorth => '환산하면';

  @override
  String journeyBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n권');
    return '$_temp0';
  }

  @override
  String journeyOrDocumentaries(int h) {
    return '또는 다큐멘터리 $h시간';
  }

  @override
  String journeyToFirstBook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '첫 책까지 $n장',
    );
    return '$_temp0';
  }

  @override
  String get journeyInARow => '연속';

  @override
  String journeyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일',
      one: '1일',
    );
    return '$_temp0';
  }

  @override
  String journeyBestActive(int best, int active, int days) {
    return '최고 $best일 · $days일 중 $active일';
  }

  @override
  String journeySubjectsOf(int n, int of) {
    return '$n / $of';
  }

  @override
  String journeySubjectsDashed(String month) {
    return '주제 · 점선: $month';
  }

  @override
  String get journeySubjects => '주제';

  @override
  String get journeyHowHard => '난이도';

  @override
  String get journeyOfThree => '/ 3';

  @override
  String get journeyHardNow => '열어 본 카드 기준.';

  @override
  String journeyHardThen(String v, String month) {
    return '열어 본 카드 기준. $month에는 $v';
  }

  @override
  String get journeyReadingTime => '읽은 시간';

  @override
  String journeyHoursMinutes(int h, String m) {
    return '$h시간 $m분';
  }

  @override
  String journeyMinutes(int m) {
    return '$m분';
  }

  @override
  String journeyMinAWeek(int now, int was) {
    return '주 $now분, 처음엔 $was분';
  }

  @override
  String journeyMinThisWeek(int m) {
    return '이번 주 $m분';
  }

  @override
  String journeyPointsOffFrom(int was) {
    return '점 어긋남, 처음엔 $was';
  }

  @override
  String journeyRungOrLess(String rung, int n) {
    return '$rung · $n 이하';
  }

  @override
  String get journeyRightWhenSure => '확신할 때 정답률';

  @override
  String journeyFromIn(String v, String month) {
    return '$month $v에서';
  }

  @override
  String get journeyMovesTitle => '알아채는 수';

  @override
  String get journeySureEmpty => '80% 이상 확신하고 답하면 나타나요.';

  @override
  String get journeyMovesEmpty => '카드 두 장에서 수를 알아채면 나타나요.';

  @override
  String get journeyMissedEmpty => '두 번째 주제에서 6번 답하면 측정돼요.';

  @override
  String get journeyFillsAsYouRead => '읽을수록 채워져요.';

  @override
  String journeyOfN(int n) {
    return '/ $n';
  }

  @override
  String journeyNewest(String name) {
    return '최근: $name';
  }

  @override
  String journeyStillWithYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '아직 기억하는 카드',
    );
    return '$_temp0';
  }

  @override
  String journeyRecallDays(int right, int of, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 뒤',
      one: '하루 뒤',
    );
    return '$_temp0 $of장 중 $right장';
  }

  @override
  String journeyRecallWeeks(int right, int of, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks주 뒤',
      one: '일주일 뒤',
    );
    return '$_temp0 $of장 중 $right장';
  }

  @override
  String journeyActiveDays(int active, int days) {
    return '$days일 중 $active일';
  }

  @override
  String get journeyMostlyMorning => '주로 아침';

  @override
  String get journeyMostlyAfternoon => '주로 오후';

  @override
  String get journeyMostlyEvening => '주로 저녁';

  @override
  String get journeyMostlyNight => '주로 밤';

  @override
  String get journeyInTime => '시대';

  @override
  String journeyYears(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString년';
  }

  @override
  String journeyFromEra(String era) {
    return '$era부터 올해까지';
  }

  @override
  String get journeyEraAncient => '고대';

  @override
  String get journeyEraMedieval => '중세';

  @override
  String get journeyEraEarlyModern => '16세기';

  @override
  String get journeyEraNineteenth => '19세기';

  @override
  String get journeyEraTwentieth => '20세기';

  @override
  String get journeyEraRecent => '2000';

  @override
  String get journeyInPlace => '지역';

  @override
  String journeyRegions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n개 지역',
    );
    return '$_temp0';
  }

  @override
  String journeyPlacesAndSpace(String list) {
    return '$list, 그리고 우주';
  }

  @override
  String get journeyRegionAmericas => '아메리카';

  @override
  String get journeyRegionEurope => '유럽';

  @override
  String get journeyRegionAsia => '아시아';

  @override
  String get journeyRegionOceania => '오세아니아';

  @override
  String get journeyRegionAfrica => '아프리카';

  @override
  String get journeyRegionMiddleEast => '중동';

  @override
  String get journeyTopics => '세부 주제';

  @override
  String journeyMet(int n) {
    return '$n개 접함';
  }

  @override
  String journeyTopicsMost(int n, String subject) {
    return '그중 $n개는 $subject';
  }

  @override
  String get journeyWords => '용어';

  @override
  String journeyNew(int n) {
    return '새로 $n개';
  }

  @override
  String get anotherOne => '다른 카드';

  @override
  String answerIs(String said) {
    return '답: $said';
  }

  @override
  String get answeredAlready => '이미 답했어요';

  @override
  String get anyCard => '어떤 주제, 어떤 선반이든, 카드 한 장';

  @override
  String betN(int n) {
    return '$n 걸기';
  }

  @override
  String get betWord => '걸기';

  @override
  String get biggerLabel => '더 큼';

  @override
  String get biggerYouGotIt => '더 큼 · 맞혔어요';

  @override
  String cameBackAfterDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일 뒤',
    );
    return '$_temp0';
  }

  @override
  String get cameBackAfterWeek => '일주일 뒤';

  @override
  String cameBackAfterWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n주 뒤',
    );
    return '$_temp0';
  }

  @override
  String get check => '확인';

  @override
  String closerDone(String said, int right, int steps) {
    return '답은 $said. $steps번 중 $right번 맞혔어요.';
  }

  @override
  String closerNoLess(String v) {
    return '아니요, $v보다 적어요.';
  }

  @override
  String closerNoMore(String v) {
    return '아니요, $v보다 많아요.';
  }

  @override
  String get closerStart => '세 단계로 좁혀 보세요.';

  @override
  String closerYesLess(String v) {
    return '맞아요, $v보다 적어요.';
  }

  @override
  String closerYesMore(String v) {
    return '맞아요, $v보다 많아요.';
  }

  @override
  String get didYouKnow => '알고 있었나요?';

  @override
  String get didYouKnowLine => '뒤집어 본 뒤: 처음 아는 건가요, 알던 건가요?';

  @override
  String get dragToSet => '끌어서 정하기';

  @override
  String get dykAgain => '다시';

  @override
  String dykKnew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '알던 카드 $n장',
      zero: '알던 카드 없음',
    );
    return '$_temp0';
  }

  @override
  String dykNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '새로 안 카드 $n장',
      zero: '오늘은 새로운 게 없어요',
    );
    return '$_temp0';
  }

  @override
  String get eraShortAncient => '고대';

  @override
  String get eraShortEarlyModern => '1500–1800년';

  @override
  String get eraShortMedieval => '중세';

  @override
  String get eraShortNineteenth => '1800년대';

  @override
  String get eraShortRecent => '2000년대';

  @override
  String get eraShortTwentieth => '1900년대';

  @override
  String get fewCards => '카드 몇 장으로';

  @override
  String get fewCardsLine => '카드 한 장으로는 설명이 안 될 때';

  @override
  String get firstLabel => '시작';

  @override
  String get forYouNow => '지금 당신을 위해';

  @override
  String get hardBadge => '어려움';

  @override
  String hidesIn(String where) {
    return '어디서: $where';
  }

  @override
  String get howSure => '나는 얼마나 확신하고, 왜 그럴까?';

  @override
  String inRange(int pts, String said) {
    return '범위 안: +$pts점. 답은 $said.';
  }

  @override
  String inYourMoves(int n) {
    return '내 수 · $n번';
  }

  @override
  String itIs(String said) {
    return '답은 $said.';
  }

  @override
  String get knewIt => '알고 있었어요';

  @override
  String get less => '적다';

  @override
  String get lookFirst => '제목을 믿기 전에 그래프를 보세요.';

  @override
  String minutesLabel(int n) {
    return '$n분';
  }

  @override
  String missedRange(String said) {
    return '빗나갔어요: 답은 $said.';
  }

  @override
  String get modeBigger => '어느 쪽이 클까?';

  @override
  String get modeCloser => '점점 가까이';

  @override
  String get modePick => '하나 고르기';

  @override
  String get modeRange => '범위에 걸기';

  @override
  String get modeSlide => '움직이기';

  @override
  String get modeStake => '베팅하기';

  @override
  String get monthShelfLine => '매달 새로운 주제, 모두에게 같아요';

  @override
  String moodMeta(int cards, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '카드 $cards장',
    );
    return '$_temp0 · $minutes분';
  }

  @override
  String get moodTime => '가진 시간';

  @override
  String get moodTitle => '기분과 시간에 맞춰';

  @override
  String get moodTone => '톤';

  @override
  String get more => '많다';

  @override
  String moreOrLess(String v) {
    return '$v보다 많을까, 적을까?';
  }

  @override
  String get moveComparedToWhat => '많은 걸까, 적은 걸까?';

  @override
  String get moveComparedToWhatLine => '‘30% 증가’는 무엇과 비교한 건지 알기 전까지 아무 의미가 없어요';

  @override
  String get askingTitle => '주제마다 한 문제';

  @override
  String askingIn(String subject) {
    return '$subject 문제';
  }

  @override
  String get askingLine => '모두에게 같아요. 먼저 답하고, 이유는 그다음에';

  @override
  String get moveSampling => '데이터에서 누가 빠졌을까?';

  @override
  String get moveSamplingLine =>
      '모든 통계는 누군가는 세고 누군가는 놓쳐요. 누가 빠졌는지에 따라 답이 뒤집힐 수 있어요';

  @override
  String nOfM(int at, int of) {
    return '$at/$of';
  }

  @override
  String get newMove => '처음 보는 수';

  @override
  String get newToMe => '처음 알았어요';

  @override
  String get notEnoughPoints => '점수가 부족해요';

  @override
  String get notSureLine => 'Astute 어디서든 카드 한 장';

  @override
  String get notSureTitle => '어디서부터 시작할지 모르겠다면?';

  @override
  String get openWord => '열기';

  @override
  String get pickOneFirst => '먼저 하나 고르세요';

  @override
  String rangeWidth(int w, int pts) {
    return '±$w · $pts점';
  }

  @override
  String get rightLastTime => '지난번엔 맞혔어요';

  @override
  String get sayFalse => '거짓';

  @override
  String get sayTrue => '참';

  @override
  String get seriesAnchors => '첫인상의 함정';

  @override
  String get seriesGrowth => '폭주하는 숫자';

  @override
  String seriesMeta(int n, int m) {
    return '카드 $n장 · 약 $m분';
  }

  @override
  String get seriesOdds => '속이는 확률';

  @override
  String get seriesRetold => '다시 쓰는 역사';

  @override
  String seriesStrand(String name) {
    return '카드 몇 장으로 보는 $name';
  }

  @override
  String get seriesStudies => '연구가 오해를 낳는 이유';

  @override
  String showAllN(int n) {
    return '$n장 모두 보기';
  }

  @override
  String get showFewer => '간단히 보기';

  @override
  String get sixtyAgain => '다시 하기';

  @override
  String sixtyIn(int s) {
    return '$s초 만에';
  }

  @override
  String get sixtyLine => '참·거짓 8문제. 직감대로';

  @override
  String get sixtyPerfect => '8문제 모두 정답.';

  @override
  String sixtyScore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '지금까지 $n개 정답',
      zero: '아직 맞힌 문제 없음',
    );
    return '$_temp0';
  }

  @override
  String get sixtySecondsFor => '초 동안\n참·거짓 8문제';

  @override
  String sixtySecondsLeft(int s) {
    return '$s초';
  }

  @override
  String get sixtyStart => '시작';

  @override
  String get sixtyTimeUp => '시간이 끝나기 전에';

  @override
  String get sixtyTitle => '60초';

  @override
  String slideOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n포인트 빗나갔어요.',
      zero: '정확해요.',
    );
    return '$_temp0';
  }

  @override
  String get stakeLabel => '걸 점수';

  @override
  String stepOf(int at, int of) {
    return '$at/$of단계';
  }

  @override
  String get surpriseMe => '깜짝 카드';

  @override
  String get tapIfBigger => '더 크면 누르기';

  @override
  String get tapToTurn => '눌러서 뒤집기';

  @override
  String get tfRight => '맞아요. 이유는 카드를 열어 보세요.';

  @override
  String tfWrong(String side) {
    return '답은 $side. 이유는 카드를 열어 보세요.';
  }

  @override
  String theAnswer(String said) {
    return '답: $said.';
  }

  @override
  String leanHint(String or) {
    return '‘$or’를 내 입장까지 밀어 보세요';
  }

  @override
  String leanHow(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '1': '조금',
      '2': '대체로',
      '3': '확고하게',
      'other': '완전히',
    });
    return '$_temp0';
  }

  @override
  String leanSays(String side, String how) {
    return '$side ($how)';
  }

  @override
  String leanTook(String side) {
    return '고른 쪽: $side';
  }

  @override
  String leanVerdict(String says) {
    return '$says. 반대편 주장은 카드를 열어 보세요.';
  }

  @override
  String get spotTitle => '거짓을 찾아보세요';

  @override
  String get spotLine => '네 가지 주장. 셋은 참, 하나는 거짓.';

  @override
  String get spotPrompt => '거짓이라고 생각하는 것을 누르세요';

  @override
  String get spotConfirm => '이게 거짓이에요';

  @override
  String get spotFound => '찾았어요. 나머지 셋은 참이에요.';

  @override
  String get spotMissed => '그건 참이에요. 거짓은 줄이 그어진 거예요.';

  @override
  String get spotWhy => '아무거나 눌러 이유를 읽어 보세요';

  @override
  String get spotYours => '내 선택';

  @override
  String get todayLabel => '오늘';

  @override
  String get toneCurious => '호기심';

  @override
  String get toneLight => '가볍게';

  @override
  String get toneSerious => '진지하게';

  @override
  String get toneTough => '어렵게';

  @override
  String get unmaskBack => '원래대로 보기';

  @override
  String get unmaskFlipped => '바로 세우기';

  @override
  String get unmaskLine => '같은 숫자, 다른 그림';

  @override
  String get unmaskStretched => '공정한 눈금으로';

  @override
  String get unmaskTitle => '그래프의 민낯';

  @override
  String get unmaskTotals => '공정하게 비교하기';

  @override
  String get unmaskTruncated => '축을 0부터';

  @override
  String get unmaskWindow => '전체 기간 보기';

  @override
  String get unmaskMisleadTitle => '오해를 부르는 그래프';

  @override
  String get unmaskMisleadLine => '숫자는 사실이에요. 속임수는 그리는 방식에 있어요.';

  @override
  String get unmaskAsk => '이 그래프는 오해를 불러요. 어떻게인지 보이나요?';

  @override
  String get unmaskShowTrick => '속임수 보기';

  @override
  String get unmaskHideTrick => '속임수 숨기기';

  @override
  String get unmaskOriginal => '원본';

  @override
  String get unmaskCorrected => '수정본';

  @override
  String unmaskTrickTruncated(String from) {
    return '축이 0이 아니라 $from에서 시작해요.';
  }

  @override
  String unmaskTrickZoomed(String low, String high) {
    return '축이 $low에서 $high까지만이라 작은 변화가 크게 보여요.';
  }

  @override
  String unmaskTrickWide(String low, String high) {
    return '축이 $low에서 $high까지라 실제 변화가 밋밋해 보여요.';
  }

  @override
  String unmaskTrickWindow(String shown, String all) {
    return '데이터는 $all인데 $shown만 보여 줘요.';
  }

  @override
  String get unmaskTrickTotals => '공정한 기준이 아니라 단순 합계를 비교해요.';

  @override
  String get unmaskTrickFlippedRise => '축이 위아래로 뒤집혀 있어 증가가 감소처럼 보여요.';

  @override
  String get unmaskTrickFlippedFall => '축이 위아래로 뒤집혀 있어 감소가 증가처럼 보여요.';

  @override
  String get whatIfTrue => '만약 사실이라면?';

  @override
  String get whatIfTrueLine => '닫은 뒤에도 계속 생각나는 카드';

  @override
  String get whatYouBelieve => '내가 믿는 것';

  @override
  String get wrongLastTime => '지난번엔 틀렸어요';

  @override
  String youLose(int n) {
    return '$n점을 잃었어요.';
  }

  @override
  String youWin(int n) {
    return '$n점을 얻었어요.';
  }

  @override
  String get yourPick => '내 선택';

  @override
  String placeNearYou(String place) {
    return '당신 근처 · $place';
  }

  @override
  String placeYourRegion(String place) {
    return '당신의 지역 · $place';
  }

  @override
  String placeYourCountry(String place) {
    return '당신의 나라 · $place';
  }

  @override
  String get sundayOneMore => '일요일: 당신을 위해 한 장 더';

  @override
  String get whereYouLive => '당신이 사는 곳';

  @override
  String get whereYouLiveLine => '먼저 당신의 도시, 그다음 지역, 그리고 나라';

  @override
  String get whereYouLiveAsk =>
      '당신의 도시, 지역, 나라에 관한 카드: 하루에 많아야 한 장, 그리고 이 선반. 도시만 저장하고, 당신이 정확히 어디 있는지는 절대 저장하지 않아요.';

  @override
  String get whereYouLiveSwitchOn => '켜기';

  @override
  String get gateUpdateTitle => 'Astute 업데이트';

  @override
  String gateUpdateLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': '새 버전이 App Store에서 기다리고 있어요',
      'google': '새 버전이 Google Play에서 기다리고 있어요',
      'other': '새 버전이 스토어에서 기다리고 있어요',
    });
    return '이 버전은 더 이상 사용할 수 없어요. $_temp0. 카드와 연속 기록은 그대로 이어져요.';
  }

  @override
  String get gateUpdateButton => '업데이트';

  @override
  String get gateSoftTitle => 'Astute 새 버전이 나왔어요';

  @override
  String gateSoftLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'App Store에서 기다리고 있어요.',
      'google': 'Google Play에서 기다리고 있어요.',
      'other': '스토어에서 기다리고 있어요.',
    });
    return '$_temp0 업데이트는 금방 끝나고, 카드와 연속 기록은 그대로예요.';
  }

  @override
  String get gateSoftLater => '나중에';

  @override
  String get gatePauseTitle => 'Astute가 잠시 쉬고 있어요';

  @override
  String get gatePauseLine =>
      '보이지 않는 곳에서 문제를 고치고 있어요. 지금까지 한 것은 모두 안전해요. 잠시 후 다시 시도해 주세요.';

  @override
  String get gatePauseTrying => '다시 시도하는 중…';

  @override
  String get gatePauseStill => '아직 쉬는 중이에요. 몇 분 뒤에 다시 시도해 주세요.';

  @override
  String purposeReadOrDoCount(int toDo, int toRead) {
    return '할 카드 $toDo장, 읽을 카드 $toRead장';
  }

  @override
  String purposeShelfCount(int toDo, int toRead) {
    return '할 것 $toDo · 읽을 것 $toRead';
  }

  @override
  String get purposeFilterToRead => '읽기';

  @override
  String get purposeFilterToDo => '하기';

  @override
  String purposeVerb(String verb) {
    String _temp0 = intl.Intl.selectLogic(verb, {
      'trueFalse': '참일까 거짓일까',
      'pick': '하나 고르기',
      'typeNumber': '숫자 입력',
      'bet': '숫자에 걸기',
      'side': '편 고르기',
      'youFirst': '먼저 답하기',
      'moveIt': '움직여 보기',
      'whatNext': '다음엔 무슨 일이?',
      'spotTrick': '속임수 찾기',
      'drawIt': '그려 보기',
      'sortThem': '분류하기',
      'putInOrder': '순서대로 놓기',
      'holdIt': '길게 누르기',
      'growSample': '표본 늘리기',
      'askWhy': '왜냐고 묻기',
      'sayPlainly': '쉽게 말하기',
      'pairUp': '짝 맞추기',
      'followClues': '단서 따라가기',
      'look': '그냥 보기',
      'listen': '듣기',
      'other': '$verb',
    });
    return '$_temp0';
  }

  @override
  String purposeVerbRead(int n) {
    return '읽기 · $n분';
  }

  @override
  String get purposeCommitNote =>
      '여기서 먼저 답하고, 카드를 열어 맞았는지 확인해 보세요. 스스로 정한 답은 더 오래 기억에 남아요.';

  @override
  String get purposeCommitTitle => '먼저 답하기';

  @override
  String get purposeCommitLine => '생각을 정한 다음 카드를 열어 보세요';

  @override
  String get purposeInYourHeadLine => '머릿속으로 구해 보는 숫자';

  @override
  String get purposeInYourHead => '머릿속으로';

  @override
  String get purposeMoveKicker => '한 수';

  @override
  String purposeMoveNew(int points) {
    return '처음 · 익히면 +$points';
  }

  @override
  String purposeMoveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': '기저율',
      'survivorship': '생존 편향',
      'regression': '평균 회귀',
      'confirmation': '확증 편향',
      'anchoring': '기준점 효과',
      'sampling': '표본',
      'confounding': '교란 변수',
      'counterfactual': '무엇과 비교해서',
      'multipleComparisons': '여러 번 시도',
      'availability': '가용성',
      'sunkCost': '매몰 비용',
      'conjunction': '결합 오류',
      'conditional': '조건부 확률',
      'independence': '독립성',
      'coincidence': '우연의 일치',
      'exponential': '기하급수적 증가',
      'reflection': '빠른 답',
      'simpson': '합계의 함정',
      'estimation': '어림하기',
      'computation': '계산하기',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': '검사가 정확하다고 내가 해당될 확률이 높은 건 아니다',
      'survivorship': '손에 쥔 데이터는 살아남은 데이터다',
      'regression': '극단은 저절로 평균으로 돌아온다',
      'confirmation': '\'예\'를 찾는 건 검증이 아니다',
      'anchoring': '처음 들은 숫자가 그다음 숫자를 모두 움직인다',
      'sampling': '누가 표본에 들어갔는지가 말할 수 있는 것을 정한다',
      'confounding': '다른 무언가가 둘 다를 일으키는 것일 수 있다',
      'counterfactual': '비교할 대상이 없으면 변화는 아무 의미가 없다',
      'multipleComparisons': '많이 시험하면 하나는 통과한다',
      'availability': '떠올리기 쉽다고 흔한 건 아니다',
      'sunkCost': '쓴 건 쓴 것, 정할 수 있는 건 남은 것뿐',
      'conjunction': '세부가 많을수록 그럴듯하지만 확률은 낮아진다',
      'conditional': '들은 정보가 확률을 바꾼다',
      'independence': '우연에는 기억이 없다',
      'coincidence': '시도가 많으면 드문 일도 흔해진다',
      'exponential': '두 배씩 느는 것에는 누구도 감이 없다',
      'reflection': '가장 먼저 떠오른 답이 확인해야 할 답이다',
      'simpson': '전체는 어느 부분도 기울지 않은 쪽으로 기울 수 있다',
      'estimation': '답할 수 없는 질문을 어림할 수 있는 조각으로 나눈다',
      'computation': '끝까지 풀 수 있는 문제',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveAsk(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': '처음부터 얼마나 흔했나?',
      'survivorship': '데이터에 끝내 들어오지 못한 건?',
      'regression': '극단이 제자리로 돌아온 것뿐일까?',
      'confirmation': '무엇이 내가 틀렸다는 걸 보여 줄까?',
      'anchoring': '어떤 숫자가 먼저 나왔나?',
      'sampling': '누가 세어졌나?',
      'confounding': '둘 다를 일으킬 다른 원인은?',
      'counterfactual': '무엇과 비교해서?',
      'multipleComparisons': '몇 가지나 시험해 봤나?',
      'availability': '흔한 걸까, 떠올리기 쉬운 것뿐일까?',
      'sunkCost': '지금부터 정할 수 있는 건 무엇인가?',
      'conjunction': '세부가 늘수록 확률은 줄지 않나?',
      'conditional': '그걸 알면 무엇이 달라지나?',
      'independence': '지난 결과가 다음을 바꾸나?',
      'coincidence': '기회는 몇 번이었나?',
      'exponential': '한 번 더 두 배가 되면?',
      'reflection': '처음 떠오른 답이 맞을까?',
      'simpson': '모든 부분이 같은 쪽으로 기울었나?',
      'estimation': '가는 길에 무엇을 어림할 수 있나?',
      'computation': '한 단계씩 계산할 수 있나?',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String get purposeStepAbove => '한 단계 위';

  @override
  String get purposeStepAboveLine => '평소 읽는 것보다 조금 더 어려운';

  @override
  String purposeThinTitle(String subject) {
    return '덜 읽은 주제: $subject';
  }

  @override
  String purposeThinLine(int percent, String subject) {
    return '$subject 주제는 $percent%만 읽었어요. 가장 적어요';
  }

  @override
  String get purposeOtherSide => '반대편';

  @override
  String get purposeOtherSideLine => '한쪽을 골랐죠. 그 반대 주장 중 가장 강한 것';

  @override
  String purposeYouSaid(String side) {
    return '내 답: $side';
  }

  @override
  String purposeCaseFor(String side) {
    return '‘$side’ 쪽의 주장';
  }

  @override
  String get purposeMechanism => '작동 원리';

  @override
  String purposeMovingUpdated(String date) {
    return '$date 업데이트';
  }

  @override
  String get purposeMovingYears => '몇 년 안에 바뀔 수 있어요';

  @override
  String get purposeMovingMonths => '올해 안에 바뀔 수 있어요';

  @override
  String get purposeWhy => '아, 그래서 그렇구나';

  @override
  String get purposeWhyLine => '하나의 원리를, 이해될 때까지';

  @override
  String purposeWhyBand(int n) {
    return '이유 · $n분';
  }

  @override
  String get purposeMe => '이건 나야';

  @override
  String get purposeMeLine => '모르는 새 하고 있는 일';

  @override
  String get purposeMeFooter => '내 얘기 같은 카드에 표시해 보세요.';

  @override
  String purposeMeMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '‘이건 나야’로 표시한 카드 $n장.',
    );
    return '$_temp0';
  }

  @override
  String get purposeAboutYou => '몰랐는데, 내 얘기네';

  @override
  String get purposeAboutYouLine => '내 몸, 내 건강, 내 확률';

  @override
  String get purposeHeadline => '헤드라인 속에';

  @override
  String get purposeHeadlineLine => '실제보다 그럴듯하게 들리는 연구와 주장';

  @override
  String get purposeTheClaim => '주장';

  @override
  String get purposeNumber => '숫자 속에';

  @override
  String get purposeNumberLine => '다시 봐야 할 확률과 퍼센트';

  @override
  String get purposeOutOfWhat => '무엇 중에서?';

  @override
  String get purposeOffer => '할인 속에';

  @override
  String get purposeOfferLine => '가격, 거래, 그리고 진짜로 내는 사람';

  @override
  String get purposeArgument => '논쟁 속에';

  @override
  String get purposeArgumentLine => '추론이 미끄러지는 곳';

  @override
  String purposeKeepHeading(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': '이런 속임수 대부분을 잡아내는 질문 한 가지',
      '2': '이런 속임수 대부분을 잡아내는 질문 두 가지',
      '3': '이런 속임수 대부분을 잡아내는 질문 세 가지',
      '4': '이런 속임수 대부분을 잡아내는 질문 네 가지',
      '5': '이런 속임수 대부분을 잡아내는 질문 다섯 가지',
      'other': '이런 속임수 대부분을 잡아내는 질문 $n가지',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': '돈',
      'work': '일과 시간',
      'clock': '시간',
      'body': '내 몸',
      'relationships': '관계',
      'belief': '내가 믿는 것',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeQuestion(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': '정말 쓰는 것에 돈을 내고 있나?',
      'work': '내일을 쉽게 시작하려면 무엇이 필요할까?',
      'clock': '내 시간은 실제로 어디로 가나?',
      'body': '내 몸에 대해 아는 게 아직도 맞을까?',
      'relationships': '가까운 사람들이 정말 필요로 하는 건?',
      'belief': '나는 얼마나 확신하고, 왜 그럴까?',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeChip(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': '돈',
      'work': '일',
      'clock': '시간',
      'body': '몸',
      'relationships': '관계',
      'belief': '내가 믿는 것',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get purposeLifeAsk => '무엇에 대해 더 좋은 질문을 원하나요?';

  @override
  String get purposeLifeFooter => '원하는 만큼 고르면 그에 관한 카드가 여기 나와요.';

  @override
  String get purposeSpotTrick => '속임수 찾기';

  @override
  String get purposeSpotTrickLine => '어떤 질문이면 잡아낼까?';

  @override
  String get purposePlayed => '오늘 해 본 것';

  @override
  String get purposePlayedOff => '평균 오차(포인트)';

  @override
  String get purposePlayedTricks => '찾아낸 속임수';

  @override
  String get purposePlayedAnswered => '선반에서 답함';

  @override
  String get purposePlayedFooter => '선반에서 한 답도 ‘오늘’에서처럼 ‘나의 여정’에 기록돼요.';

  @override
  String purposeOf(int n, int of) {
    return '$of개 중 $n';
  }

  @override
  String purposeSetRead(int n, int of) {
    return '$of장 중 $n장 읽음';
  }

  @override
  String purposeSetDone(int n) {
    return '$n장 모두 읽었어요. 선반이 다시 돌아오면 새 카드가 더해져요.';
  }

  @override
  String get purposeComplete => '완성';

  @override
  String get purposeStampsFooter => '카드를 읽을 때마다 우표가 하나씩 붙어요.';

  @override
  String get purposeSets => '내 세트';

  @override
  String get purposeSetsLine => '읽기만 해도 돼요. 답하지 않아도 세트가 채워져요.';

  @override
  String get purposeTomorrow => '내일의 선반';

  @override
  String get purposeTomorrowLine => '선반은 매일 바뀌어요. 다음은 이것들';

  @override
  String get purposeEnd => '탐색의 끝이에요';

  @override
  String get purposeEndLine => '내일 만나요';

  @override
  String get betsRangeTitle => '범위에 걸기';

  @override
  String get betsRangeLine => '좁게 걸수록, 맞히면 더 많이 받아요';

  @override
  String betsRangeWidth(int w, int pts) {
    return '±$w · $pts점';
  }

  @override
  String get betsBet => '걸기';

  @override
  String betsInRange(int pts, String said) {
    return '범위 안: +$pts점. 답은 $said.';
  }

  @override
  String betsMissedRange(String said) {
    return '빗나갔어요: 답은 $said.';
  }

  @override
  String get betsYourGuess => '내 추측';

  @override
  String get betsAnsweredAlready => '이미 답했어요';

  @override
  String get betsOpenCard => '카드 열기';

  @override
  String betsWalletSays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오늘 $n점 남았어요',
    );
    return '$_temp0';
  }

  @override
  String get betsSlipTitle => '내 베팅 내역';

  @override
  String betsSlipToday(String points) {
    return '오늘 $points';
  }

  @override
  String get betsSlipEmpty => '아직 베팅이 없어요. 거는 베팅은 모두 여기에 쌓여요.';

  @override
  String get betsSlipTipTwice => '확신이 들 때는 좁게 거세요. 두 배를 받아요.';

  @override
  String get betsSlipTipThrice => '확신이 들 때는 좁게 거세요. 세 배를 받아요.';

  @override
  String betsSlipTipTimes(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '확신이 들 때는 좁게 거세요. $times배를 받아요.',
    );
    return '$_temp0';
  }

  @override
  String betsSlipNarrow(int right, int n) {
    return '좁은 베팅 적중: $n번 중 $right번.';
  }

  @override
  String betsSlipSure(int right, int n, int pct) {
    return '$n번 중 $right번 맞혔고, 평균 확신은 $pct%.';
  }

  @override
  String get betsRight => '맞음';

  @override
  String get betsWrong => '틀림';

  @override
  String betsOneIn(String n) {
    return '$n분의 1';
  }

  @override
  String get betsOneInLabel => '분모';

  @override
  String betsScore(int right, int steps) {
    return '$steps번 중 $right번';
  }

  @override
  String betsScoreSentence(int right, int steps) {
    return '$steps번 중 $right번 맞혔어요.';
  }

  @override
  String get betsStakeTitle => '베팅하기';

  @override
  String betsStakeLine(int points) {
    return '하루 $points점. 이기면 건 점수가 두 배가 돼요';
  }

  @override
  String get betsStakeLabel => '걸 점수';

  @override
  String betsBetN(int n) {
    return '$n 걸기';
  }

  @override
  String get betsPickFirst => '먼저 하나 고르세요';

  @override
  String get betsNotEnough => '점수가 부족해요';

  @override
  String betsWin(int n) {
    return '$n점을 얻었어요.';
  }

  @override
  String betsLose(int n) {
    return '$n점을 잃었어요.';
  }

  @override
  String betsYouWereSure(int pct) {
    return '$pct% 확신했어요.';
  }

  @override
  String get betsFriendTitle => '친구와 내기';

  @override
  String get betsFriendLine => '문제를 보내고, 나중에 추측을 비교해 보세요';

  @override
  String get betsFriendNote =>
      '내 추측은 이 휴대폰에만 남아요. 카드는 답과 함께 가니, 먼저 친구의 추측을 물어보세요.';

  @override
  String betsFriendNoteSaid(String said) {
    return '내 추측은 $said. 카드는 답과 함께 가니, 먼저 친구의 추측을 물어보세요.';
  }

  @override
  String get betsFriendSend => '친구에게 보내기';

  @override
  String get betsFriendCopy => '문제 복사';

  @override
  String get betsFriendCopied => '문제를 복사했어요';

  @override
  String get betsFriendAsk => '네 생각은?';

  @override
  String get betsNumberTitle => '내 숫자';

  @override
  String get betsNumberLine => '정하고, 고정하고, 얼마나 빗나갔는지 보세요';

  @override
  String get betsLock => '확정';

  @override
  String get betsSpotOn => '정확해요.';

  @override
  String betsCloseEnough(String by) {
    return '거의 맞았어요: $by 차이.';
  }

  @override
  String betsOffBy(String by) {
    return '$by 차이.';
  }

  @override
  String get betsYou => '나';

  @override
  String get betsAnswer => '답';

  @override
  String get betsBiggerTitle => '어느 쪽이 클까?';

  @override
  String get betsBiggerLine => '계산해 볼 수 있는 두 숫자. 더 큰 쪽을 누르세요';

  @override
  String get betsTapIfBigger => '더 크면 누르기';

  @override
  String get betsBiggerGotIt => '더 큼 · 맞혔어요';

  @override
  String get betsBigger => '더 큼';

  @override
  String get betsYourPick => '내 선택';

  @override
  String get betsOr => '또는';

  @override
  String get betsBiggerFoot => '숫자마다 카드의 답이에요. 고른 뒤 누르면 그 카드가 열려요.';

  @override
  String betsBiggerScore(int right, int n) {
    return '$n번 중 $right번 맞혔어요.';
  }

  @override
  String get betsCloserTitle => '점점 가까이';

  @override
  String betsCloserLine(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      'other': '많다·적다 $steps단계로 숫자에 다가가요',
    });
    return '$_temp0';
  }

  @override
  String betsCloserStart(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      'other': '$steps단계로 좁혀 보세요.',
    });
    return '$_temp0';
  }

  @override
  String betsMoreOrLess(String v) {
    return '$v보다 많을까, 적을까?';
  }

  @override
  String betsStepOf(int at, int of) {
    return '$at/$of단계';
  }

  @override
  String get betsMore => '많다';

  @override
  String get betsLess => '적다';

  @override
  String betsCloserYesMore(String v) {
    return '정답: $v보다 많아요.';
  }

  @override
  String betsCloserYesLess(String v) {
    return '정답: $v보다 적어요.';
  }

  @override
  String betsCloserNoMore(String v) {
    return '오답: $v보다 많아요.';
  }

  @override
  String betsCloserNoLess(String v) {
    return '오답: $v보다 적어요.';
  }

  @override
  String betsCloserExact(String said) {
    return '답은 정확히 $said.';
  }

  @override
  String betsCloserDone(String said, int right, int steps) {
    return '답은 $said. $steps번 중 $right번 맞혔어요.';
  }

  @override
  String get betsMagnitudeTitle => '자릿수 맞히기';

  @override
  String get betsMagnitudeLine => '10일까, 1000일까, 100만일까? 크기를 골라요';

  @override
  String get betsMagnitudeRight => '자릿수가 맞았어요.';

  @override
  String betsMagnitudeOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '자릿수가 $n단계 빗나갔어요.',
    );
    return '$_temp0';
  }

  @override
  String get betsDayTitle => '오늘의 베팅';

  @override
  String get betsDayLine => '추측을 확정하고, 얼마나 빗나갔는지 보세요';

  @override
  String get betsDayTag => '오늘의 베팅';

  @override
  String get betsDayTagSame => '오늘의 베팅 · 모두에게 같은 문제';

  @override
  String get betsLockIn => '확정';

  @override
  String betsItIs(String said) {
    return '답은 $said.';
  }

  @override
  String betsPointsOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n퍼센트포인트 빗나갔어요.',
      zero: '정확해요.',
    );
    return '$_temp0';
  }

  @override
  String screensQuoted(String text) {
    return '“$text”';
  }

  @override
  String get screensExpertTitle => '전문가처럼 생각하기';

  @override
  String get screensExpertLine => '각자 늘 던지는 질문, 그리고 그 질문이 필요한 카드';

  @override
  String get screensExpertStatistician => '통계학자';

  @override
  String get screensExpertStatisticianAs => '통계학자처럼 생각하기';

  @override
  String get screensExpertStatisticianAsks => '무엇과 비교해서, 전체 중 몇인가요?';

  @override
  String get screensExpertEconomist => '경제학자';

  @override
  String get screensExpertEconomistAs => '경제학자처럼 생각하기';

  @override
  String get screensExpertEconomistAsks => '누가 돈을 내고, 무엇을 포기하나요?';

  @override
  String get screensExpertHistorian => '역사학자';

  @override
  String get screensExpertHistorianAs => '역사학자처럼 생각하기';

  @override
  String get screensExpertHistorianAsks => '그때 사람들은 무엇을 알았을까요?';

  @override
  String get screensExpertDoctor => '의사';

  @override
  String get screensExpertDoctorAs => '의사처럼 생각하기';

  @override
  String get screensExpertDoctorAsks => '얼마나 흔하고, 다른 무엇일 수 있을까요?';

  @override
  String get screensExpertScientist => '과학자';

  @override
  String get screensExpertScientistAs => '과학자처럼 생각하기';

  @override
  String get screensExpertScientistAsks => '틀렸다면 어떻게 알 수 있을까요?';

  @override
  String get screensDotsTitle => '점과 점 잇기';

  @override
  String get screensDotsLine => '주제를 고르면 다른 주제와 만나는 곳이 보여요';

  @override
  String screensDotsMeets(int subjects, int cards) {
    String _temp0 = intl.Intl.pluralLogic(
      subjects,
      locale: localeName,
      other: '주제 $subjects개와',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '카드 $cards장에서 만나요',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String get screensDotsWhere => '만나는 곳';

  @override
  String get screensDotsWhereLine => '질문 하나, 보는 방법 둘';

  @override
  String get screensAskTitle => '무엇을 이해하고 싶나요?';

  @override
  String get screensAskHint => '무엇이든 물어보거나, 단어를 입력하세요';

  @override
  String get screensAskTry => '예를 들어';

  @override
  String get screensAskClear => '질문 지우기';

  @override
  String screensAskFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '카드 $n장이 답해요',
    );
    return '$_temp0';
  }

  @override
  String get screensAskNone => '아직 그에 관한 카드가 없어요';

  @override
  String get screensAskNoneLine => '질문을 남겨 두세요. 답하는 카드가 생기면 여기, 질문 아래에 나와요.';

  @override
  String get screensAskKeep => '질문 남겨 두기';

  @override
  String get screensAskKept => '남겨 둠';

  @override
  String get screensAskedTitle => '내가 한 질문';

  @override
  String get screensAskedLine => '그리고 답해 준 카드';

  @override
  String get screensAskedAnswered => '답변';

  @override
  String get screensAskedWaiting => '아직 답하는 카드가 없어요. 생기면 여기에 나와요.';

  @override
  String get screensAskedForget => '이 질문 잊기';

  @override
  String get screensAskedForgotten => '질문을 지웠어요';

  @override
  String get screensWhyTitle => '계속 왜냐고 묻기';

  @override
  String get screensWhyLine => '답 하나가 다음 질문을 불러요';

  @override
  String get screensWhyAsk => '왜?';

  @override
  String screensWhyBottom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '왜를 $n번 물었어요.',
    );
    return '$_temp0 이 질문은 여기가 끝이에요.';
  }

  @override
  String get screensWhyAgain => '처음부터';

  @override
  String get screensWhyHoles => '토끼굴 더 보기';

  @override
  String get screensWhyHolesLine => '저마다 왜를 몇 번씩 파고들어요';

  @override
  String screensWhyCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '왜 $n번',
    );
    return '$_temp0';
  }

  @override
  String get screensWhyDeeper => '더 깊이';

  @override
  String screensWhySource(String source) {
    return '출처: $source';
  }

  @override
  String screensWhyDepth(int at, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      at,
      locale: localeName,
      other: '왜 $of번 중 $at번',
    );
    return '$_temp0';
  }

  @override
  String get screensTimeTitle => '시간 여행';

  @override
  String get screensTimeLine => '한 번에 한 시대씩, 올해까지. 끌어서 여행하세요';

  @override
  String get screensTimeCaption => '몇 년 전. 눈금 하나마다 열 배 더 거슬러 올라가요.';

  @override
  String get screensTimeNow => '지금';

  @override
  String get screensTimeEarlier => '더 옛날로';

  @override
  String get screensTimeLater => '지금 쪽으로';

  @override
  String get screensEraAncient => '고대 세계';

  @override
  String get screensEraAncientWhen => '500년 이전';

  @override
  String get screensEraMedieval => '중세';

  @override
  String get screensEraMedievalWhen => '500년~1500년';

  @override
  String get screensEraEarlyModern => '근세';

  @override
  String get screensEraEarlyModernWhen => '1500년~1800년';

  @override
  String get screensEraNineteenth => '19세기';

  @override
  String get screensEraNineteenthWhen => '1800년~1900년';

  @override
  String get screensEraTwentieth => '지난 세기';

  @override
  String get screensEraTwentiethWhen => '1900년~2000년';

  @override
  String get screensEraRecent => '이번 세기';

  @override
  String get screensEraRecentWhen => '2000년 이후';

  @override
  String get screensMindTitle => '생각 바꾸기';

  @override
  String get screensMindLine => '읽기 전에 내 생각을 말하고, 읽은 뒤에 다시';

  @override
  String get screensMindClaim => '주장';

  @override
  String get screensMindBefore => '읽기 전';

  @override
  String get screensMindTap => '내 생각을 탭하세요';

  @override
  String get screensMindKnow => '우리가 아는 것';

  @override
  String get screensMindNow => '이제는?';

  @override
  String get screensMindAgain => '다시 탭하세요';

  @override
  String screensMindLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '0': '전혀 동의 안 함',
      '1': '동의 안 함',
      '2': '잘 모르겠음',
      '3': '동의함',
      'other': '매우 동의함',
    });
    return '$_temp0';
  }

  @override
  String screensMindToward(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '근거 쪽으로 $n칸 다가갔어요.',
    );
    return '$_temp0';
  }

  @override
  String get screensMindSame => '그대로예요. 카드 한 장은 한 장일 뿐이에요.';

  @override
  String get screensMindAlready => '읽기 전부터 근거와 같은 생각이었어요.';

  @override
  String get screensMindAway => '근거에서 멀어졌어요. 다시 읽어 볼 만해요.';

  @override
  String get screensMindFirst => '먼저 내 생각부터. 읽기 전에 한 번만 탭하세요.';

  @override
  String screensMindChanged(int changed, int total) {
    return '$total개 중 $changed개에서 생각이 바뀌었어요.';
  }

  @override
  String get screensMindFoot => '생각이 바뀌었다면, 카드가 제 몫을 한 거예요.';

  @override
  String get screensSayTitle => '오늘 밤 말해 보기';

  @override
  String get screensSayLine => '저녁 자리에 가져갈 한마디. 말했다면 탭하세요';

  @override
  String get screensSayTonight => '오늘 밤의 한마디';

  @override
  String get screensSaySaid => '말했어요';

  @override
  String get screensSayDone => '이미 말했어요';

  @override
  String screensSayWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '이번 주에 $n번 말했어요.',
      zero: '이번 주에는 아직 말한 게 없어요.',
    );
    return '$_temp0';
  }

  @override
  String get screensSayCounts => '말한 한마디는 이번 주 인기 카드에도 반영돼요.';

  @override
  String get screensFrontName => 'The Astute';

  @override
  String get screensFrontEdition => '오늘 판';

  @override
  String get screensFrontSame => '모두에게 같아요';

  @override
  String get screensFrontLead => '머리기사';

  @override
  String get screensFrontNumbers => '숫자로 보기';

  @override
  String get screensFrontCorrections => '바로잡습니다';

  @override
  String get screensFrontPuzzle => '오늘의 퍼즐';

  @override
  String get screensFrontEnd => '오늘 판은 여기까지';

  @override
  String get screensFrontTomorrow => '내일 판은 아침에 나와요';

  @override
  String exploreDayRead(int read, int of) {
    return '오늘: $of개 중 $read개 읽음';
  }

  @override
  String exploreDayLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n개 남음',
    );
    return '$_temp0';
  }

  @override
  String get exploreDayDone => '모두 읽음';

  @override
  String get exploreDayOpen => '오늘의 카드로 가기';

  @override
  String get exploreGameNone => '지금은 할 수 있는 게임이 없어요. 내일 다시 오세요.';

  @override
  String get challengesTitle => '챌린지';

  @override
  String get challengesLine => '판단과 추정을 위한 짧은 연습, 하나에 몇 분이면 됩니다.';

  @override
  String challengesPage(int n, int of) {
    return '$of페이지 중 $n페이지';
  }

  @override
  String get gamePlay => '시작하기';

  @override
  String get sixtyRules =>
      '주장 8개를 1분 안에 참인지 거짓인지 판단합니다. 빠르게 판단하는 능력을 잽니다. 우리가 읽는 대부분은 그렇게 판단되니까요.';

  @override
  String get sixtyReview => '주장 8개';

  @override
  String get gameRight => '정답';

  @override
  String get gameWrong => '오답';

  @override
  String get gameUnanswered => '미응답';

  @override
  String get gameNext => '다음 챌린지';

  @override
  String sixtyShareHead(String date) {
    return 'Astute · 60초 · $date';
  }

  @override
  String sixtyShareScore(int n, int of, int s) {
    return '$of개 중 $n개 정답 · $s초';
  }

  @override
  String sixtySecondsLeftLabel(int s) {
    String _temp0 = intl.Intl.pluralLogic(
      s,
      locale: localeName,
      other: '$s초 남음',
    );
    return '$_temp0';
  }

  @override
  String get gameReview => '카드';

  @override
  String get gameTomorrow => '새 라운드는 내일';

  @override
  String get gameContinue => '이어하기';

  @override
  String gameShareHead(String game, String date) {
    return 'Astute · $game · $date';
  }

  @override
  String gameShareScore(int n, int of) {
    return '$of개 중 $n개 정답';
  }

  @override
  String gameCardsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오늘 $n장',
    );
    return '$_temp0';
  }

  @override
  String get gameAllRight => '모두 정답이에요.';

  @override
  String gamePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n점');
    return '$_temp0';
  }

  @override
  String get gameSeeResult => '결과 보기';

  @override
  String get gameNextCard => '다음';

  @override
  String get spotOnce => '하루에 한 번만 골라요';

  @override
  String get spotGotIt => '틀린 것을 찾아냈어요.';

  @override
  String get spotMissedIt => '그게 아니에요. 그건 사실이에요.';

  @override
  String get tfRules =>
      '대부분이 틀리는 주장들이에요. 참인지 거짓인지 답한 뒤 이유를 읽어 보세요. 판단력을 잽니다. 사실인 것과 뻔해 보이기만 하는 것을 가려내는 힘이죠.';

  @override
  String get inOrderTitle => '순서대로';

  @override
  String get inOrderRules =>
      '카드 속 네 가지 사건, 연도는 가려져 있어요. 일어난 순서대로 놓으세요. 시간 순서를 가늠하는 감각을 잽니다. 원인은 결과보다 먼저 오니, 모든 설명의 첫 시험이죠.';

  @override
  String get inOrderFirst => '가장 먼저 일어난 사건을 누르세요.';

  @override
  String get inOrderNext => '이제 그다음 사건을 누르세요.';

  @override
  String get inOrderReady => '모두 놓았어요.';

  @override
  String get inOrderCheck => '순서 확인';

  @override
  String inOrderPlaced(int n) {
    return '$n번째';
  }

  @override
  String inOrderYours(int n) {
    return '내 순서: $n';
  }

  @override
  String get inOrderPerfect => '모두 제자리예요.';

  @override
  String get timeGap => '가려진 연도';

  @override
  String get whatYearTitle => '몇 년도?';

  @override
  String get whatYearRules =>
      '연도가 가려진 세 가지 사건. 각각의 연도를 다이얼로 맞추세요. 가까울수록 점수가 높고, 최대 10점이에요. 일이 언제 일어났는지에 대한 감각을 잽니다.';

  @override
  String whatYearPoints(int n, int of) {
    return '$of점 중 $n점';
  }

  @override
  String get whatYearPerfect => '모든 연도가 정확해요.';

  @override
  String whatYearOffInAll(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '모두 합쳐 $n년 차이예요.',
    );
    return '$_temp0';
  }

  @override
  String whatYearSaid(String guess, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '내 답: $guess · $points점',
    );
    return '$_temp0';
  }

  @override
  String whatYearOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n년 차이',
    );
    return '$_temp0';
  }

  @override
  String whatYearEarlier(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n년 앞으로',
    );
    return '$_temp0';
  }

  @override
  String whatYearLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n년 뒤로',
    );
    return '$_temp0';
  }

  @override
  String get whatYearDial => '연도';

  @override
  String get beforeAfterTitle => '전일까 후일까?';

  @override
  String get beforeAfterRules =>
      '여섯 가지 사건이 차례로 나와요. 각각 위의 사건보다 전인지 후인지 답하세요. 순서 감각을 잽니다.';

  @override
  String get beforeAfterBefore => '전';

  @override
  String get beforeAfterAfter => '후';

  @override
  String beforeAfterAsk(String year) {
    return '$year년 이전일까 이후일까?';
  }

  @override
  String beforeAfterSaidBefore(String year) {
    return '내 답: $year년 이전';
  }

  @override
  String beforeAfterSaidAfter(String year) {
    return '내 답: $year년 이후';
  }

  @override
  String get beforeAfterStart => '여기서 시작했어요';

  @override
  String get beforeAfterPerfect => '하나도 틀리지 않았어요.';

  @override
  String biggerPairsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오늘 $n쌍',
    );
    return '$_temp0';
  }

  @override
  String get sixtySkill => '직감';

  @override
  String get spotSkill => '분별력';

  @override
  String get tfSkill => '판단력';

  @override
  String get biggerSkill => '비교';

  @override
  String get closerSkill => '추정';

  @override
  String get magnitudeSkill => '규모 감각';

  @override
  String get rangeSkill => '보정';

  @override
  String get stakeSkill => '확신';

  @override
  String get numberSkill => '정밀성';

  @override
  String get inOrderSkill => '연대기';

  @override
  String get whatYearSkill => '연대 추정';

  @override
  String get beforeAfterSkill => '순서';

  @override
  String get sixtyAsks => '1분 동안 주장 8개.';

  @override
  String get spotAsks => '주장 4개, 그중 하나는 거짓.';

  @override
  String get tfAsks => '대부분이 틀리는 주장들.';

  @override
  String get biggerAsks => '두 숫자, 어느 쪽이 클까요?';

  @override
  String get closerAsks => '한 걸음씩 숫자에 다가가기.';

  @override
  String get magnitudeAsks => '알맞은 10의 거듭제곱 찾기.';

  @override
  String get rangeAsks => '딱 필요한 만큼 넓은 범위.';

  @override
  String get stakeAsks => '확신한 만큼 점수를 걸기.';

  @override
  String get numberAsks => '숫자 하나로 정하기.';

  @override
  String get inOrderAsks => '네 가지 사건, 이른 순서로.';

  @override
  String get whatYearAsks => '사건을 그 해에 놓기.';

  @override
  String get beforeAfterAsks => '앞 사건과 비교해 전인지 후인지.';

  @override
  String get challengeBest => '최고 기록';

  @override
  String get challengeToday => '오늘';

  @override
  String get challengeAccuracy => '정답률';

  @override
  String get challengeTime => '시간';

  @override
  String challengeSeconds(int s) {
    return '$s초';
  }

  @override
  String get challengePersonalBest => '개인 최고 기록';

  @override
  String challengeAboveChance(int n, int of) {
    return '우연보다 높습니다. 무작위로 고르면 평균 $of개 중 $n개입니다.';
  }

  @override
  String challengeAtChance(int n, int of) {
    return '우연과 같은 수준입니다. 무작위로 고르면 평균 $of개 중 $n개입니다.';
  }

  @override
  String challengeBelowChance(int n, int of) {
    return '우연보다 낮습니다. 무작위로 고르면 평균 $of개 중 $n개입니다.';
  }

  @override
  String sixtyUnanswered(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '시간이 다 되어 주장 $n개가 답하지 않은 채 남았습니다.',
    );
    return '$_temp0';
  }

  @override
  String get challengeAgain => '한 번 더';

  @override
  String get spotRules =>
      '네 가지 주장 중 셋은 참, 하나는 거짓이에요. 거짓을 찾아보세요. 근거 있는 주장과 그럴듯하게 들리기만 하는 주장을 얼마나 잘 가려내는지 잽니다.';

  @override
  String get spotAsk => '거짓이라고 생각하는 주장을 누르세요.';

  @override
  String get biggerRules =>
      '두 숫자는 각각 카드 질문의 답이에요. 더 크다고 생각하는 쪽을 누르세요. 비율 감각을 잽니다.';

  @override
  String get biggerAsk => '답이 더 큰 카드를 누르세요.';

  @override
  String biggerRight(String big, String small) {
    return '정답: $big, $small보다 커요.';
  }

  @override
  String biggerWrong(String big, String small) {
    return '오답: $big, $small보다 커요.';
  }

  @override
  String get closerRules =>
      '한 비율에 한 걸음씩 다가가세요. 매번 남은 범위의 가운데보다 많은지 적은지 답하세요. 어림하는 능력을 잽니다.';

  @override
  String closerDoneSteps(String said, int right, int steps) {
    return '답은 $said. $steps단계 중 $right단계를 맞혔어요.';
  }

  @override
  String closerExactSteps(String said, int right, int steps) {
    return '답은 정확히 $said. $steps단계 중 $right단계를 맞혔어요.';
  }

  @override
  String closerStepsRight(int right, int steps) {
    return '$steps단계 중 $right단계를 맞혔어요.';
  }

  @override
  String get magnitudeRules =>
      '십, 천, 아니면 백만? 답에 가장 가까운 10의 거듭제곱을 고르세요. 규모 감각을 잽니다. 정확한 숫자보다 더 중요한 감각이죠.';

  @override
  String get rangeRules =>
      '추정값을 정한 뒤 그 주위로 범위를 정하세요. 범위가 좁을수록 답이 그 안에 들 때 더 많은 점수를 얻어요. 보정 능력을 잽니다. 내가 얼마나 아는지 아는 힘이죠.';

  @override
  String rangeOption(int w, int pts) {
    return '±$w · $pts점';
  }

  @override
  String rangeIn(String said, int pts) {
    String _temp0 = intl.Intl.pluralLogic(
      pts,
      locale: localeName,
      other: '답은 $said. 범위 안이에요, +$pts점.',
    );
    return '$_temp0';
  }

  @override
  String rangeOut(String said) {
    return '답은 $said. 범위 밖이에요.';
  }

  @override
  String stakeRules(int points) {
    return '답을 고르고 하루 $points점 중에서 점수를 거세요. 맞으면 건 점수가 두 배, 틀리면 잃어요. 확신을 잽니다. 아는 것에, 아는 것에만 거는 힘이죠.';
  }

  @override
  String stakeWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '정답: $n점을 얻었어요.',
    );
    return '$_temp0';
  }

  @override
  String stakeLost(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오답: $n점을 잃었어요.',
    );
    return '$_temp0';
  }

  @override
  String get numberRules =>
      '버튼으로 숫자 하나를 정하고 확정하세요. 정밀함을 잽니다. 숫자 하나에 걸어야 할 때 얼마나 가까이 가는지요.';

  @override
  String tfRightIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': '정답: 참이에요.',
      'other': '정답: 거짓이에요.',
    });
    return '$_temp0';
  }

  @override
  String tfWrongIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': '오답: 참이에요.',
      'other': '오답: 거짓이에요.',
    });
    return '$_temp0';
  }

  @override
  String inOrderTold(int n, int of) {
    return '$of개 중 $n개가 제자리에 있어요.';
  }

  @override
  String get whatYearYours => '내 연도';

  @override
  String get whatYearExactly => '정확한 연도예요';

  @override
  String beforeAfterRight(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': '정답: $year년, $above년 이전이에요.',
      'other': '정답: $year년, $above년 이후예요.',
    });
    return '$_temp0';
  }

  @override
  String beforeAfterWrong(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': '오답: $year년, $above년 이전이에요.',
      'other': '오답: $year년, $above년 이후예요.',
    });
    return '$_temp0';
  }

  @override
  String get challengeAnswer => '정답';

  @override
  String get challengeYouSaid => '내 답';

  @override
  String get challengePoints => '점수';

  @override
  String get challengeThisRound => '이번 라운드';

  @override
  String get challengeLeftToday => '오늘 남은 점수';

  @override
  String exploreSubjectLevel(String subject, int n) {
    return '$subject, 레벨 $n';
  }

  @override
  String exploreBecauseSaved(String question) {
    return '보관한 ‘$question’ 때문에';
  }

  @override
  String get todaySeeAgain => '다시 보기';

  @override
  String get todaySeeAgainHint => '오늘의 카드를 처음부터 전체 화면으로 다시';

  @override
  String get yourFiveFromToday => '오늘의 내 카드 5장';

  @override
  String get dayMomentTitle => '오늘의 다섯 장, 완료.';

  @override
  String get dayMomentLater => '나중에';

  @override
  String get yourDayCard => '당신의 하루';

  @override
  String get tuneTitle => '믹스 조정';

  @override
  String get tuneEntryLine => '주제별로 얼마나, 그리고 어떤 부분을';

  @override
  String get tuneLearned => '좋아한 카드와 버린 카드에 따라 이미 조정되었어요. 밀어서 바꿀 수 있어요.';

  @override
  String get tuneFresh => '주제를 밀어서 더 많이 또는 적게 볼 수 있어요.';

  @override
  String get tuneHowMuch => '각각 얼마나';

  @override
  String get tuneInsideLine =>
      '가장 좋아한 부분이 먼저 나와요. 탭하면 건너뛰고, 길게 누르면 안을 볼 수 있어요.';

  @override
  String get tuneSave => '저장';

  @override
  String get tuneHoldHint => '장르를 길게 누르면 안의 작은 주제들이 열립니다';

  @override
  String get shareDayTitle => '오늘을 공유하기';

  @override
  String get shareDayRead => '카드 5장, 다 읽음';

  @override
  String get shareDayTurn => '하루 다섯 장. 이제 당신 차례.';

  @override
  String shareDaySure(int n) {
    return '확신 $n%';
  }

  @override
  String get shareDayHeadline => '오늘의 다섯 장';

  @override
  String get shareFormatCover => '표지';

  @override
  String get shareFormatList => '목록';

  @override
  String get shareFormatStory => '스토리';

  @override
  String crowdGotRight(int n) {
    return '독자의 $n%가 맞혔어요';
  }

  @override
  String crowdGotWrong(int n) {
    return '독자의 $n%도 틀렸어요';
  }

  @override
  String get challengeFriend => '친구에게 도전장';

  @override
  String get challengeLine => '이거 맞힐 수 있어?';

  @override
  String pathFree(int n) {
    return '$n장 무료';
  }

  @override
  String pathMoreTitle(int n) {
    return '이 코스에 $n장이 더 있어요.';
  }

  @override
  String get pathMoreLine =>
      '모든 코스를 끝까지, 가장 쉬운 카드부터 가장 어려운 카드까지. 매주 새 코스도 열려요.';

  @override
  String get pathMoreGo => '코스 전체 읽기';

  @override
  String get paywallPathsTitle => '모든 코스를, 끝까지.';

  @override
  String get paywallPathsMark => '끝까지.';

  @override
  String get paywallPathsLine => '첫 코스는 전부 무료. Astute+는 모든 코스.';

  @override
  String get widgetAskTitle => '내일의 첫 카드를 홈 화면에.';

  @override
  String get widgetAskLine => '앱을 열지 않아도 매일 아침 새 카드, 그리고 옆에 연속 기록까지.';

  @override
  String get widgetAskStepHold => '홈 화면의 빈 곳을 길게 누르세요.';

  @override
  String get widgetAskStepAppleAdd => '편집을 누른 다음 위젯 추가를 누르세요.';

  @override
  String get widgetAskStepApplePick => 'Astute를 찾아 크기를 고르고 위젯 추가를 누르세요.';

  @override
  String get widgetAskStepAndroidAdd => '위젯을 누르세요.';

  @override
  String get widgetAskStepAndroidPick =>
      'Astute를 찾아 위젯을 길게 누른 채 원하는 곳으로 끌어다 놓으세요.';

  @override
  String get widgetAskLockScreen =>
      '잠금 화면에도 둘 수 있어요. 잠금 화면을 길게 누른 다음 사용자화를 누르세요.';

  @override
  String get widgetAskPin => '홈 화면에 추가';

  @override
  String get widgetAskGotIt => '알겠어요';

  @override
  String get widgetAskNotNow => '나중에';

  @override
  String pathCardOf(int n, int total) {
    return '$total장 중 $n번째';
  }

  @override
  String get pathDoorNext => '코스 다음 카드';

  @override
  String get shareSendCard => '카드 보내기';

  @override
  String get shareAsImage => '이미지로';

  @override
  String get shareCopyLink => '링크 복사';

  @override
  String get shareTargetMessages => '메시지';

  @override
  String get shareCopied => '복사됨';

  @override
  String get shareAnswerNote => '친구는 먼저 질문을 봐요. 답은 카드 페이지에서 한 번만 누르면 나와요.';

  @override
  String get shareWhichSide => '너는 어느 쪽이야?';

  @override
  String get rereadRight => '처음엔 맞혔어요.';

  @override
  String get rereadWrong => '처음엔 틀렸어요.';

  @override
  String betsDayShareLine(int off) {
    String _temp0 = intl.Intl.pluralLogic(
      off,
      locale: localeName,
      other: '$off포인트 차이였어',
      zero: '정확히 맞혔어',
    );
    return 'Astute 오늘의 베팅: $_temp0. 더 잘할 수 있어?';
  }

  @override
  String get playTheCard => '카드 플레이';

  @override
  String get openTheCard => '카드 열기';

  @override
  String get perkPathsTitle => '모든 코스를 끝까지';

  @override
  String get perkPathsLine => '첫 코스는 전부 무료. Astute+는 모든 코스.';

  @override
  String get journeyStrongest => '강한 주제';

  @override
  String get journeyMostMissed => '약한 주제';

  @override
  String journeyRightShare(String pct) {
    return '정답률 $pct';
  }

  @override
  String get journeyChangedMind => '생각이 바뀜';

  @override
  String get journeyNewToYou => '처음 알게 됨';

  @override
  String journeyReactedOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '물어본 카드 $n장 중',
    );
    return '$_temp0';
  }

  @override
  String journeyKnewAlready(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n장은 이미 알았음',
    );
    return '$_temp0';
  }

  @override
  String get storyLabTitle => '나의 여정, 하나의 이야기로';

  @override
  String get storyLabNote => '새 버전 · 테스트 중, TestFlight 전용';

  @override
  String get storyChapterWeek => '이번 주';

  @override
  String get storyChapterWhere => '지금 위치';

  @override
  String get storyChapterReason => '생각하는 방식';

  @override
  String get storyChapterPractice => '연습';

  @override
  String get storyChapterStory => '나의 이야기';

  @override
  String get journeyChapterKnow => '알고 있는 것';

  @override
  String get journeyChapterHabits => '나의 습관';

  @override
  String get journeyChapterCoach => '나에 대한 노트';

  @override
  String get coachTeaser =>
      '이번 주 당신의 생각 방식을, 요청하면 AI가 써 줘요. 잘한 점, 조심할 함정, 다음에 해볼 것.';

  @override
  String get coachRead => '이번 주 메모 읽기';

  @override
  String storyHeadlineSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '확신을 갖고 답했을 때 10번 중 $n번 맞혔어요.',
    );
    return '$_temp0';
  }

  @override
  String get storyBetter => '지난주보다 나아졌어요.';

  @override
  String get storyWorse => '지난주보다 조금 낮아졌어요.';

  @override
  String storyHeadlineStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일 연속이에요. 흐름을 이어가세요.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineStrong(String subject, String pct) {
    return '$subject에서는 $pct 맞히고 있어요.';
  }

  @override
  String storyHeadlineRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '카드 $n장을 읽었어요. 여정은 여기서 시작돼요.',
      zero: '첫 카드가 기다리고 있어요.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadWeek(int n, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      week,
      locale: localeName,
      other: '지금까지 카드 $n장, 이번 주에 $week장을 읽었어요.',
      zero: '지금까지 카드 $n장을 읽었어요. 이번 주는 아직이에요.',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadAllWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '카드 $n장을 모두 이번 주에 읽었어요.',
      one: '지금까지 카드 1장을 읽었어요.',
    );
    return '$_temp0';
  }

  @override
  String storySaidRight(String sure, String right) {
    return '확신은 $sure, 정답률은 $right예요.';
  }

  @override
  String storySaidRightToGo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '확신 정도를 함께 고른 답이 $n개 더 있으면 측정돼요.',
    );
    return '$_temp0';
  }

  @override
  String storyOverconfident(String subject, int points) {
    return '너무 확신하는 주제: $subject, $points점 차이';
  }

  @override
  String get storyUnlock => 'Astute+로 보기';

  @override
  String storyPracticeMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '확신했는데 틀린 $n장',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeChanged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '생각을 바꾼 $n장',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeBlind(String subject) {
    return '$subject 새 카드 5장';
  }

  @override
  String get storyPracticeNone => '아직 연습할 게 없어요. 카드 몇 장에 답하면 생겨요.';

  @override
  String get storyFirstCard => '첫 카드';

  @override
  String storyReached(String level) {
    return '달성: $level';
  }

  @override
  String storyBestStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '최고 연속: $n일',
    );
    return '$_temp0';
  }

  @override
  String storyCardsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '카드 $n장 읽음',
    );
    return '$_temp0';
  }

  @override
  String get storyToday => '오늘';

  @override
  String get storySeePath => '길 보기';

  @override
  String exploreFreshCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '위에 새 카드 $n장',
    );
    return '$_temp0';
  }

  @override
  String get exploreUpToDate => '모두 봤어요. 지금은 새로운 게 없어요.';

  @override
  String get deeperTitle => '더 깊이';

  @override
  String get deeperSimple => '쉽게 설명해 줘';

  @override
  String get deeperWhy => '왜 중요한가';

  @override
  String get deeperSides => '양쪽 입장';

  @override
  String get deeperExample => '일상 속 예시';

  @override
  String get deeperQuiz => '새로운 상황으로 시험해 보기';

  @override
  String get deeperQuizRight => '정답이에요.';

  @override
  String get deeperQuizWrong => '조금 아쉬워요.';

  @override
  String get mathsDailySolve => '풀어 보기';

  @override
  String get mathsDailySolved => '해결';

  @override
  String get mathsDailyMissed => '이번엔 아쉽게도';

  @override
  String get mathsDailyTomorrow => '내일 새 문제';

  @override
  String get mathsDailyAnother => '비슷한 문제 하나 더';

  @override
  String goalShelf(String goal) {
    return '도움이 되는 곳: $goal';
  }

  @override
  String get goalDecide => '일상의 결정';

  @override
  String get goalPeople => '사람들';

  @override
  String get goalBusiness => '일과 비즈니스';

  @override
  String get goalMoney => '돈과 쇼핑';

  @override
  String get goalHealth => '건강';

  @override
  String get goalDecideLine => '선택, 위험, 확률을 감이 아닌 근거로.';

  @override
  String get goalNews => '뉴스와 SNS';

  @override
  String get goalNewsLine => '헤드라인, 통계, 게시물: 무엇이 진짜인지.';

  @override
  String get goalPeopleLine => '누가 나를 설득하려 하는지, 그리고 이해받는 법.';

  @override
  String get goalBusinessLine => '협상, 인센티브, 아이디어 뒤의 숫자.';

  @override
  String get goalMoneyLine => '가격, 할인, 이자: 거래 속 함정.';

  @override
  String get goalHealthLine => '다이어트, 치료법, 연구: 근거가 말하는 것.';

  @override
  String mathsDailyStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일 연속',
    );
    return '$_temp0';
  }

  @override
  String get deeperYourTake => '내 생각, 분석';

  @override
  String get deeperYourTakeHint => '어떻게 생각하는지 적어 보세요…';

  @override
  String get deeperAnalyse => '분석하기';

  @override
  String get deeperAsk => '이 카드에 대해 묻기';

  @override
  String get deeperAskHint => '질문…';

  @override
  String get deeperSend => '묻기';

  @override
  String get deeperSource => '출처';

  @override
  String get deeperOpenSource => '원문 열기';

  @override
  String get deeperAiNote => 'AI가 답해요. 틀릴 수도 있어요.';

  @override
  String get deeperBusy => '생각 중…';

  @override
  String get deeperTomorrow => '오늘은 여기까지. 내일 또.';

  @override
  String get deeperTryAgain => '전달되지 않았어요. 잠시 후 다시 시도하세요.';

  @override
  String get deeperUnavailable => '지금은 이용할 수 없어요. 나중에 다시 시도하세요.';

  @override
  String get deeperPaused => '오늘의 답변은 잠시 멈췄어요. 내일 다시 이어져요.';

  @override
  String newsOutlets(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n개 매체',
    );
    return '$_temp0';
  }

  @override
  String newsHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n시간 전',
      zero: '방금',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일 전',
      one: '어제',
    );
    return '$_temp0';
  }

  @override
  String get newsWorld => '국제';

  @override
  String get newsKeyPoints => '핵심';

  @override
  String get newsBehind => '뉴스의 이면';

  @override
  String get newsMeansForYou => '나에게 어떤 의미인가';

  @override
  String get newsMeans => '어떤 의미인가';

  @override
  String get newsHappenedBefore => '전에도 있었던 일';

  @override
  String get newsSources => '출처';

  @override
  String get newsMadeFrom => 'Astute가 이 기사들을 바탕으로 쓰고, 기사와 대조해 확인했어요.';

  @override
  String get newsWhyItMatters => '왜 중요한가';

  @override
  String get deeperDeclined => '이건 답할 수 없어요.';

  @override
  String get deeperPlusOnly => 'Astute+로';

  @override
  String get deeperSimpleLead => '이 카드의 생각을, 호기심 많은 열 살 아이에게 들려주듯이.';

  @override
  String get deeperSidesLead => '양쪽의 가장 강한 논거와, 무엇이 결론을 낼지.';

  @override
  String get deeperExampleLead => '평범한 하루 속에서 이 생각이 드러나는 순간.';

  @override
  String get deeperQuizLead => '카드에 없는 상황: 질문 하나, 답 셋.';

  @override
  String get deeperYourTakeLead => '내 추론에서 탄탄한 부분, 흔들리는 부분, 그리고 그것을 시험할 질문.';

  @override
  String get deeperAskLead => '카드를 보고 궁금해진 것이면 무엇이든.';

  @override
  String get deeperSideA => '한쪽 입장';

  @override
  String get deeperSideB => '다른 쪽 입장';

  @override
  String get deeperVersus => 'VS';

  @override
  String get deeperRetry => '다시 시도';

  @override
  String get deeperSimpleGo => '설명 듣기';

  @override
  String get deeperSidesGo => '양쪽 입장 보기';

  @override
  String get deeperExampleGo => '예시 보기';

  @override
  String get deeperQuizGo => '시험해 보기';

  @override
  String get bookOfTheWeek => '이번 주의 책';

  @override
  String bookIdeas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '아이디어 $n개',
    );
    return '$_temp0';
  }

  @override
  String bookMoreTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '이 책의 아이디어 $n개 더',
    );
    return '$_temp0';
  }

  @override
  String get bookMoreLine => '책 전체는 Astute+로. 무료 책은 매주 새로 바뀌어요.';

  @override
  String get bookMoreGo => '책 전체 읽기';

  @override
  String bookMinutes(int n) {
    return '$n분';
  }

  @override
  String get bookStart => '읽기 시작';

  @override
  String get bookContinue => '이어서 읽기';

  @override
  String get bookAgain => '다시 읽기';

  @override
  String get bookTheIdeas => '아이디어';

  @override
  String get bookRecommendedBy => '추천한 사람';

  @override
  String get bookFreeThisWeek => '이번 주 무료';

  @override
  String get booksSeeAll => '모두 보기';

  @override
  String get booksLibraryTitle => '모든 책';

  @override
  String get bookDoneTitle => '완독';

  @override
  String bookDoneLine(int ideas, int minutes) {
    return '핵심 아이디어 $ideas개, $minutes분.';
  }

  @override
  String bookDoneCount(int count) {
    return '다 읽은 책: $count권';
  }

  @override
  String get bookDoneNext => '다음 책';

  @override
  String get bookDoneGo => '열기';

  @override
  String bookRetold(String title, String author) {
    return '$author의 『$title』에 담긴 아이디어를 Astute의 말로 풀었어요. 책 전체는 서점에서 만나 보세요.';
  }

  @override
  String get foundersTitle => '창업자들이 읽는 책';

  @override
  String founderBookCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '책 $n권',
    );
    return '$_temp0';
  }

  @override
  String get founderTheirBooks => '추천한 책';

  @override
  String founderRole(String id, String role) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'bill_gates': '마이크로소프트 공동 창업자',
      'warren_buffett': '버크셔 해서웨이를 키운 투자자',
      'mark_zuckerberg': '페이스북 창업자',
      'charlie_munger': '버크셔 해서웨이에서 워런 버핏의 동업자',
      'marc_andreessen': '넷스케이프와 앤드리슨 호로위츠 공동 창업자',
      'tobi_lutke': '쇼피파이 창업자',
      'naval_ravikant': '엔젤리스트 공동 창업자',
      'other': '$role',
    });
    return '$_temp0';
  }

  @override
  String founderWhere(String id, String where) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'gates_summer': 'GatesNotes, 여름 추천 도서',
      'berkshire_meeting': '버크셔 해서웨이 연례 주주총회',
      'berkshire_letter': '버크셔 해서웨이 주주들에게 보낸 편지',
      'year_of_books': '페이스북의 ‘A Year of Books’',
      'publisher_praise': '출판사에 보낸 추천사',
      'ferriss_five': 'The Tim Ferriss Show, 지금까지 읽은 최고의 책 다섯 권 중 하나로',
      'other': '$where',
    });
    return '$_temp0';
  }

  @override
  String founderAbout(String name) {
    return '$name이(가) 공개적으로 추천한 책들로, 인용한 말과 그 말을 한 곳을 함께 담았습니다. $name은(는) Astute와 아무 관련이 없습니다.';
  }

  @override
  String founderPhoto(String author, String licence) {
    return '사진: $author, $licence, Wikimedia Commons, 잘라 냄';
  }

  @override
  String founderAlso(String names) {
    return '함께 추천한 사람: $names';
  }

  @override
  String get firstCardTitle => '첫 번째 카드';

  @override
  String get firstCardSwipeOn => '밀어서 계속하기';

  @override
  String get trialOfferTitle => 'Astute+ 전체를 체험해 보세요.';

  @override
  String get trialOfferMark => 'Astute+';

  @override
  String get trialOfferLine => '어느 쪽을 골라도 오늘의 카드 다섯 장이 기다리고 있어요.';

  @override
  String get trialStepToday => '오늘';

  @override
  String get trialStepTodayLine => 'Astute+ 전체가 열려요. 결제되지 않아요.';

  @override
  String trialStepDay(int day) {
    return '$day일째';
  }

  @override
  String trialStepReminderLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '알림으로 알려 드려요: $days일 남았어요.',
    );
    return '$_temp0';
  }

  @override
  String get trialStepChargeLine => '매년 갱신돼요. 24시간 전까지 해지하면 결제되지 않아요.';

  @override
  String get trialOfferStart => '무료 체험 시작하기';

  @override
  String get trialOfferFree => '무료로 계속하기';

  @override
  String get paywallStepFree => '모두 무료';

  @override
  String get paywallStepRemind => '미리 알려드려요';

  @override
  String get paywallChargedToday => '오늘 결제 · 언제든 취소 가능';

  @override
  String paywallGoalTitle(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': '더 나은 결정을 하고 싶은 사람을 위해.',
      'money': '돈 앞에서 속지 않는 사람을 위해.',
      'people': '사람을 이해하고 싶은 사람을 위해.',
      'news': '헤드라인에 속지 않는 사람을 위해.',
      'health': '건강에 대해 근거를 원하는 사람을 위해.',
      'business': '일에서 분명하게 보고 싶은 사람을 위해.',
      'other': '분명하게 보고 싶은 사람을 위해.',
    });
    return '$_temp0';
  }

  @override
  String paywallGoalMark(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': '더 나은 결정',
      'money': '돈 앞에서',
      'people': '사람을 이해',
      'news': '헤드라인',
      'health': '근거',
      'business': '분명하게',
      'other': '분명하게',
    });
    return '$_temp0';
  }

  @override
  String paywallMadeLine(String subjects) {
    return '$subjects에서, 당신의 수준에 맞는 카드 매일 다섯 장. 틀린 카드는 몸에 밸 때까지 다시 옵니다. 그리고 매주 달라지는 자신을 보게 됩니다.';
  }

  @override
  String subjectsTwo(String a, String b) {
    return '$a, $b';
  }

  @override
  String subjectsThree(String a, String b, String c) {
    return '$a, $b, $c';
  }

  @override
  String get firstWeekTitle => '첫 일주일';

  @override
  String get firstMonthTitle => '첫 한 달';

  @override
  String firstOfferDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '읽은 날 $n일',
    );
    return '$_temp0';
  }

  @override
  String get firstWeekBest => '첫 주의 베스트 카드';

  @override
  String get firstMonthBest => '첫 달의 베스트 카드';

  @override
  String firstOfferBestWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'said': '누군가에게 이야기한 카드예요.',
      'liked': '마음에 든 카드예요.',
      'saved': '저장한 카드예요.',
      'changed': '생각을 바꿔 준 카드예요.',
      'right': '맞힌 카드예요.',
      'other': '간직한 카드예요.',
    });
    return '$_temp0';
  }

  @override
  String firstOfferTrialTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+ $days일 무료',
    );
    return '$_temp0';
  }

  @override
  String get firstOfferPlusLine => '매일 다섯 장 모두 당신에게 맞춰, 모든 코스와 15분에 읽는 책까지.';

  @override
  String get firstOfferNotNow => '나중에';

  @override
  String get listenEntry => '오늘의 다섯 장 듣기';

  @override
  String get listenEntryShort => '듣기';

  @override
  String get listenTitle => '오늘의 다섯 장';

  @override
  String get listenQuestion => '질문';

  @override
  String get listenThink => '생각해 보세요…';

  @override
  String get listenAnswer => '답';

  @override
  String get listenPreparing => '목소리를 준비하는 중…';

  @override
  String get listenWaiting => '다음 카드가 오는 중…';

  @override
  String get listenFreeNote => '첫 카드는 무료, 나머지는 Astute+로.';

  @override
  String get listenOfferTitle => '오늘의 나머지 카드를 읽어 드려요';

  @override
  String get listenOfferLine =>
      'Astute+와 함께라면 매일 다섯 장 모두를, 화면이 잠긴 채로도 들을 수 있어요.';

  @override
  String get listenNothing => '이 카드에는 들을 내용이 없어요';

  @override
  String get listenCardUnavailable => '지금은 이용할 수 없어요';

  @override
  String get listenUnavailable => '지금은 듣기를 이용할 수 없어요. 나중에 다시 시도해 주세요.';

  @override
  String get listenTomorrow => '오늘 들을 수 있는 건 여기까지. 내일 또.';

  @override
  String get listenDone => '오늘의 카드를 모두 들었어요.';

  @override
  String get listenAgain => '다시 듣기';

  @override
  String get listenNextCard => '다음 카드';

  @override
  String summaryReadIn(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes분 만에 읽기',
    );
    return '$_temp0';
  }

  @override
  String get summaryContinue => '이어서 읽기';

  @override
  String get summaryAgain => '다시 읽기';

  @override
  String summaryPartOf(int part, int of) {
    return '$of개 중 $part번째 파트';
  }

  @override
  String summaryMinutesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n분 남음',
    );
    return '$_temp0';
  }

  @override
  String summaryListenFor(int minutes) {
    return '듣기 · $minutes분';
  }

  @override
  String get summaryPause => '일시정지';

  @override
  String get summaryResume => '이어서 듣기';

  @override
  String get summaryFreeNote => '첫 파트는 무료, 나머지는 Astute+로.';

  @override
  String get summaryTitle => '요약';

  @override
  String get summaryNowPlaying => '재생 중';

  @override
  String get summaryNextPart => '다음 파트';

  @override
  String get summaryFinish => '다 읽기';

  @override
  String get summaryContents => '목차';

  @override
  String summaryDoneTitle(String title) {
    return '$title을(를) 다 읽었어요';
  }

  @override
  String get summaryDoneLine => '이 책의 카드로 아이디어를 오래 기억하세요.';

  @override
  String get summaryToCards => '카드로 보는 아이디어';

  @override
  String get summaryBackToBook => '책으로 돌아가기';

  @override
  String get summaryGateTitle => '요약의 나머지는 Astute+에서';

  @override
  String summaryGateLine(int parts) {
    return '모든 책의 $parts개 파트를 읽고 들을 수 있어요. 이번 주의 책은 누구나 무료예요.';
  }

  @override
  String get summaryNeedsNetwork => '이 요약은 한 번 인터넷 연결이 필요해요.';

  @override
  String get bookAudioBack => '15초 뒤로';

  @override
  String get bookAudioWaiting => '다음 파트를 불러오는 중…';

  @override
  String get bookAudioDone => '끝까지 들었어요.';

  @override
  String get bookAudioOfferTitle => '책의 나머지를 들어 보세요';

  @override
  String get bookAudioOfferLine =>
      'Astute+와 함께라면 모든 요약을 끝까지 들려드려요. 화면이 잠겨 있어도요.';

  @override
  String get bookAudioStop => '듣기 중지';

  @override
  String get bookAudioOpen => '플레이어 열기';

  @override
  String get inviteSection => '친구';

  @override
  String get inviteRow => '친구 초대하기';

  @override
  String get inviteRowLine => '두 사람 모두 Astute+ 1주일';

  @override
  String get inviteCodeRow => '코드가 있나요?';

  @override
  String get inviteCodeAccepted => '코드가 확인됐어요';

  @override
  String get inviteCodeAcceptedLine => '첫날을 마치면 1주일이 시작돼요';

  @override
  String get inviteSheetLine =>
      '친구에게 내 코드를 보내세요. 친구가 첫날의 카드 다섯 장을 마치면 두 사람 모두 Astute+를 1주일 받아요.';

  @override
  String get inviteYourCode => '내 코드';

  @override
  String get inviteCopy => '복사';

  @override
  String get inviteSend => '초대 보내기';

  @override
  String inviteRules(int cap) {
    return 'Astute+를 사용한 적 없는 새 계정에 해당해요. 나는 1년에 최대 $cap주를 받을 수 있어요.';
  }

  @override
  String inviteWeeksSoFar(int n, int cap) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '올해 $cap주 중 $n주',
    );
    return '$_temp0';
  }

  @override
  String inviteCapped(int cap) {
    return '올해의 $cap주를 모두 받았어요. 친구는 그래도 1주일을 받아요.';
  }

  @override
  String inviteMessage(String code, String link) {
    return 'Astute에 초대할게요. 하루 다섯 장의 카드로 머리를 깨우는 앱이에요. 내 코드 $code로 첫날을 마치면 우리 둘 다 Astute+를 1주일 받아요.\n$link';
  }

  @override
  String inviteMessageCapped(String code, String link) {
    return 'Astute에 초대할게요. 하루 다섯 장의 카드로 머리를 깨우는 앱이에요. 내 코드 $code로 첫날을 마치면 Astute+를 1주일 받아요.\n$link';
  }

  @override
  String get inviteCodeTitle => '친구의 코드';

  @override
  String get inviteCodeLine =>
      '친구가 보낸 코드를 입력하세요. 첫날을 마치면 두 사람 모두 Astute+를 1주일 받아요.';

  @override
  String get inviteCodeUse => '코드 사용하기';

  @override
  String get inviteCodeWaitingLine =>
      '첫날의 카드 다섯 장을 마치세요. 그러면 Astute+ 1주일이 시작돼요. 나와 나를 초대한 친구 모두에게요.';

  @override
  String get inviteRefusedUnknown => '존재하지 않는 코드예요. 글자를 확인하고 다시 시도하세요.';

  @override
  String get inviteRefusedOwn => '내 코드예요. 친구에게 보내세요.';

  @override
  String get inviteRefusedUsed => '이미 친구의 코드를 사용했어요.';

  @override
  String get inviteRefusedLate => '코드는 만든 지 1주일이 안 된 새 계정에만 쓸 수 있어요.';

  @override
  String get inviteRefusedPlus => '코드는 Astute+를 사용한 적 없는 계정에만 쓸 수 있어요.';

  @override
  String get inviteSuccessTitle => '친구가 선물한 Astute+ 1주일.';

  @override
  String get inviteSuccessPlan => 'Astute+ · 1주일';

  @override
  String inviteSuccessUntil(String date) {
    return '$date까지';
  }

  @override
  String get inviteSuccessFoot => '결제도 해지도 필요 없어요. 이후에는 무료 요금제로 돌아가요.';

  @override
  String inviteEarned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '친구 $n명이 첫날을 마쳤어요. 나에게 Astute+ $n주.',
    );
    return '$_temp0';
  }

  @override
  String get firstDayTitle => '첫날을 마쳤어요';

  @override
  String firstDayRight(int right, int total) {
    return '$total개 중 $right개를 맞혔어요.';
  }

  @override
  String get firstDayRemind => '내일 알려 주세요';

  @override
  String firstDayReminded(String time) {
    return '내일 $time에 알려 드릴게요.';
  }

  @override
  String firstDaySureEven(int sure, int right, int total) {
    return '$sure% 확신했고, $total개 중 $right개를 맞혔어요. 거의 딱 맞아요.';
  }

  @override
  String firstDaySureUnder(int sure, int right, int total) {
    return '$sure% 확신했고, $total개 중 $right개를 맞혔어요. 생각보다 더 많이 알고 있어요.';
  }

  @override
  String firstDaySureOver(int sure, int right, int total) {
    return '$sure% 확신했고, $total개 중 $right개를 맞혔어요. 며칠이면 내 ‘확신’의 가치가 보여요.';
  }

  @override
  String get firstDayOpensTomorrow => '내일';

  @override
  String get firstDaySeeYou => '내일 만나요';

  @override
  String get earlyReadingTag => '잠정 결과';

  @override
  String earlyReadingAll(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n번 답했고, 모두 맞았어요',
      two: '두 번 답했고, 두 번 다 맞았어요',
      one: '한 번 답했고, 맞았어요',
    );
    return '지금까지: $level%라고 $_temp0.';
  }

  @override
  String earlyReadingNone(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n번 답했고, 모두 틀렸어요',
      two: '두 번 답했고, 두 번 다 틀렸어요',
      one: '한 번 답했고, 틀렸어요',
    );
    return '지금까지: $level%라고 $_temp0.';
  }

  @override
  String earlyReadingSome(int level, int n, int right) {
    return '지금까지: $level%라고 $n번 답했고, 그중 $right번 맞았어요.';
  }

  @override
  String get journeyClearEyebrow => '이번 주 공개';

  @override
  String journeyClearBlind(String subject) {
    return '나의 사각지대: $subject';
  }

  @override
  String journeyClearStrong(String subject) {
    return '나의 강점: $subject';
  }

  @override
  String journeyClearShare(String pct, int n) {
    return '이 주제 최근 $n번의 답 중 정답률 $pct.';
  }

  @override
  String journeyClearMemoryDays(int days, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 뒤에도',
      two: '이틀 뒤에도',
      one: '하루 뒤에도',
    );
    return '$_temp0 $of장 중 $right장을 기억해요.';
  }

  @override
  String journeyClearMemoryWeeks(int weeks, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks주 뒤에도',
      one: '일주일 뒤에도',
    );
    return '$_temp0 $of장 중 $right장을 기억해요.';
  }

  @override
  String get journeyClearBlindNotYet =>
      '두 주제에서 각각 6번 답하면, 가장 많이 틀리는 주제가 여기 나와요.';

  @override
  String get journeyClearStrongNotYet => '한 주제에서 6번 답하면, 가장 강한 주제가 여기 나와요.';

  @override
  String journeyClearSureNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '확신 정도를 함께 고른 답이 $n개 더 있으면, 여기 잠정 결과가 나와요.',
    );
    return '$_temp0';
  }

  @override
  String get journeyClearMemoryNotYet =>
      '카드는 2일, 7일, 21일 뒤에 다시 와요. 몇 장을 아직 기억하는지 여기 나와요.';

  @override
  String get journeyPreviewDoor => '매주 다른 수치 하나. 나머지는 Astute+로 열려요.';

  @override
  String weekSheetOf(String date) {
    return '$date부터 한 주';
  }

  @override
  String weekSheetRightValue(int right, int n) {
    return '$n개 중 $right개';
  }

  @override
  String get weekSheetRightLabel => '정답';

  @override
  String weekSheetAcross(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '답 $n개 기준',
    );
    return '$_temp0';
  }

  @override
  String get weekSheetOverLabel => '너무 확신하는 주제';

  @override
  String get weekSheetMemoryLabel => '아직 기억하는 것';

  @override
  String get weekSheetAccount => '어떤 휴대폰에서도 이번 주를 간직하세요';

  @override
  String giftTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일 동안 Astute+는 당신의 것이에요.',
    );
    return '$_temp0';
  }

  @override
  String get giftMark => '당신의 것';

  @override
  String get giftLine => '카드 등록 없이, 해지할 것도 없어요.';

  @override
  String get giftStepEndLine => '무료 요금제로 돌아가요. 결제되는 건 없어요.';

  @override
  String get giftStart => '읽기 시작하기';

  @override
  String giftEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+는 $days일 더 당신의 것이에요.',
      one: '오늘이 Astute+ 마지막 날이에요.',
    );
    return '$_temp0';
  }

  @override
  String giftPlanUntil(String date) {
    return 'Astute+ · $date까지 선물';
  }

  @override
  String get giftEndEyebrow => '선물 기간이 끝났어요';

  @override
  String giftEndTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+와 함께한 $days일.',
    );
    return '$_temp0';
  }

  @override
  String get giftEndDaysLabel => '읽은 날';

  @override
  String giftEndBackRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '틀렸다가 다시 맞힘',
    );
    return '$_temp0';
  }

  @override
  String get giftLossTitle => '오늘부터 무료 요금제에서는';

  @override
  String giftLossRandom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '다섯 장 중 $n장은 무작위로 와요.',
    );
    return '$_temp0';
  }

  @override
  String get giftLossMisses => '틀린 카드는 더 이상 다섯 장에 돌아오지 않고, 탐색에서 기다려요.';

  @override
  String get giftLossAsk => '카드마다 쓰던 어시스턴트는 Astute+에만 있어요.';

  @override
  String get giftKeep => 'Astute+ 계속 쓰기';

  @override
  String sixthRandomToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오늘 다섯 장 중 $n장은 무작위였어요.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTodayPlus => 'Astute+였다면 다섯 장 모두 당신을 위해 골랐을 거예요.';

  @override
  String sixthRandomTomorrow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '내일 다섯 장 중 $n장은 무작위로 와요.',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTomorrowPlus =>
      'Astute+라면 다섯 장 모두 당신을 위해: 당신의 믹스에서, 당신의 수준으로.';

  @override
  String sixthSureWrong(String sure) {
    return '오늘 $sure 확신했던 카드를 틀렸어요.';
  }

  @override
  String get sixthSureWrongPlus => 'Astute+라면 그 카드가 다섯 장에 다시 와요.';

  @override
  String sixthMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '틀렸던 카드 $n장이 돌아와 탐색에서 기다리고 있어요.',
    );
    return '$_temp0';
  }

  @override
  String get sixthMissesPlus => 'Astute+라면 틀린 카드가 하루 한 장씩 다섯 장에 돌아와요.';

  @override
  String sixthLevel(String subject, int right, int of) {
    return '$subject에서는 $of개 중 $right개를 맞히고 있어요.';
  }

  @override
  String sixthLevelPlus(String subject) {
    return 'Astute+라면 $subject 카드가 한 단계 올라가요.';
  }

  @override
  String get paywallScience =>
      '보정은 측정할 수 있고, 피드백으로 훈련할 수 있어요. Astute는 당신의 보정을 측정해요.';

  @override
  String get paywallScienceSource => '예측 연구: Tetlock, Mellers';

  @override
  String get paywallWarnBefore => '결제 이틀 전에 알려 드려요';

  @override
  String get plusInTheAppAndroid =>
      'Astute+는 앱에서 이용할 수 있어요. Android에 Astute를 받아 무료 체험을 시작하세요. iPhone 버전은 곧 나와요.';

  @override
  String get exploreCapTitle => '오늘의 탐색은 여기까지예요.';

  @override
  String exploreCapLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '다섯 장 외에 $n장을 읽었어요. 내일 또 있어요.',
    );
    return '$_temp0';
  }

  @override
  String get exploreCapPlus => 'Astute+라면 탐색에 끝이 없어요.';

  @override
  String todayLineSure(int right, int asked, int sure) {
    return '어제는 $asked개 중 $right개, 확신은 $sure%였어요.';
  }

  @override
  String todayLineRight(int right, int asked) {
    return '어제는 $asked개 중 $right개.';
  }

  @override
  String get todayLineRead => '어제는 다섯 장을 모두 읽었어요.';

  @override
  String todayLineFirstSubject(String subject) {
    return '오늘은 처음으로 $subject 카드가 있어요.';
  }

  @override
  String freezeSavedLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days일을 건너뛰었지만 연속 기록은 안전해요.',
      one: '어제는 건너뛰었지만 연속 기록은 안전해요.',
    );
    return '$_temp0';
  }

  @override
  String freezeCoversLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '하루를 건너뛰어도 연속 기록은 이어져요. 프리즈가 $n개 있어요.',
      one: '하루를 건너뛰어도 연속 기록은 이어져요. 프리즈가 1개 있어요.',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentEyebrow => '연속';

  @override
  String streakMomentUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '일',
      one: '일',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentWeek => '꼬박 일주일. 내일은 다섯 장 중 한 장이 더 당신을 위해 골라져요.';

  @override
  String streakMomentNext(int next) {
    return '내일이면 $next일이에요.';
  }

  @override
  String get deeperWatchMore => '영상으로 보기';

  @override
  String get introTopicsTitle => '스무 개 주제';

  @override
  String get introMixTitle => '믹스는 당신이 정합니다';

  @override
  String get introMixLine => '주제를 내리면 덜 보이고, 끄면 사라집니다.';

  @override
  String get introThirtyTitle => '하루 2분';

  @override
  String get introThirtyLine => '알림 하나, 카드 다섯 장, 그리고 끊고 싶지 않은 연속 기록.';

  @override
  String introNotifyWhen(String time) {
    return '내일 $time';
  }

  @override
  String get introNotifyLine => '오늘의 다섯 장이 준비됐어요.';

  @override
  String get introOneOfFive => '1 / 5';

  @override
  String get introDayOne => '2일째';

  @override
  String get introTapTomorrow => '내일 탭해서 확인하세요';

  @override
  String get introDayOneTomorrow => '1일째 · 오늘';

  @override
  String get introDaySevenStreak => '7일째 · 첫 연속 기록';

  @override
  String get introRainLine => '매일 아침, 스무 개 주제 전체에서 새로 다섯 장.';

  @override
  String get gameStepSixty1 => '주장 8개, 1분';

  @override
  String get gameStepSixty2 => '참 또는 거짓을 빠르게';

  @override
  String get gameStepSixty3 => '연속 정답을 이어가세요';

  @override
  String get gameStepBigger1 => '카드 두 장, 숫자 두 개';

  @override
  String get gameStepBigger2 => '더 큰 쪽을 누르세요';

  @override
  String get gameStepBigger3 => '진짜 숫자를 알아보세요';

  @override
  String get gameStepRange1 => '숫자를 추측하세요';

  @override
  String get gameStepRange2 => '범위의 폭을 고르세요';

  @override
  String get gameStepRange3 => '좁고 정확할수록 점수가 커요';

  @override
  String get gameStepOrder1 => '역사의 네 순간';

  @override
  String get gameStepOrder2 => '순서대로 놓으세요';

  @override
  String get gameStepOrder3 => '연도를 확인하세요';

  @override
  String get gameVerdictTop => '완벽해요!';

  @override
  String get gameVerdictGood => '훌륭해요!';

  @override
  String get gameVerdictOk => '잘했어요';

  @override
  String get gameVerdictLow => '계속해 보세요';

  @override
  String get gameNoBest => '첫 번째 라운드';

  @override
  String get personalWhyTitle => '왜 배우고 싶나요?';

  @override
  String get personalWhyLine => '나와 가장 가까운 것을 골라요.';

  @override
  String get personalWhyWork => '일 때문에';

  @override
  String get personalWhyWorkLine => '하는 일에 더 날카롭게';

  @override
  String get personalWhyCuriosity => '호기심 때문에';

  @override
  String get personalWhyCuriosityLine => '세상이 어떻게 돌아가는지 알고 싶어요';

  @override
  String get personalWhyImpress => '감탄을 사고 싶어서';

  @override
  String get personalWhyImpressLine => '저녁 자리에서 꺼낼 이야기';

  @override
  String get personalTimeTitle => '하루에 얼마나?';

  @override
  String get personalTimeLine => '조금씩 꾸준히가 가끔 길게보다 낫습니다.';

  @override
  String personalMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get personalTime2Line => '커피 한 잔 시간';

  @override
  String get personalTime5Line => '카드 다섯 장, 여유롭게';

  @override
  String get personalTime10Line => '카드 다섯 장과 그 이유까지';

  @override
  String get personalWhenTitle => '주로 언제 읽나요?';

  @override
  String get personalWhenLine => '그 시간에 알려 드릴게요. 언제든 바꿀 수 있어요.';

  @override
  String get personalWhenMorning => '아침에';

  @override
  String get personalWhenLunch => '쉬는 시간에';

  @override
  String get personalWhenEvening => '저녁에';

  @override
  String get personalGoalTitle => '목표를 정해요';

  @override
  String personalGoalLine(int minutes) {
    return '하루 $minutes분. 며칠 연속으로 할까요?';
  }

  @override
  String get personalGoalUnit => '일 연속';

  @override
  String get personalGoalPopular => '추천';

  @override
  String personalGoalCommit(int days) {
    return '$days일 해볼게요';
  }

  @override
  String get personalGoalMeaning3 => '첫 맛보기';

  @override
  String get personalGoalMeaning3Line => '나에게 맞는지 알아보기에 충분해요.';

  @override
  String get personalGoalMeaning7 => '꽉 찬 일주일';

  @override
  String get personalGoalMeaning7Line => '7일, 카드 서른다섯 장.';

  @override
  String get personalGoalMeaning14 => '꽉 찬 2주';

  @override
  String get personalGoalMeaning14Line => '14일, 카드 일흔 장.';

  @override
  String get personalGoalMeaning30 => '꽉 찬 한 달';

  @override
  String get personalGoalMeaning30Line => '30일, 카드 백쉰 장.';

  @override
  String personalGoalCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '새로 알게 될 것 $count개',
    );
    return '$_temp0';
  }

  @override
  String get paywallWhyWorkTitle => '일에서,\n더는 속지 않게.';

  @override
  String get paywallWhyWorkMark => '속지 않게.';

  @override
  String get paywallWhyCuriousTitle => '호기심은 많게,\n속는 일은 적게.';

  @override
  String get paywallWhyCuriousMark => '호기심은 많게,';

  @override
  String get paywallWhyImpressTitle => '가장 좋은 이야기.\n게다가 진짜.';

  @override
  String get paywallWhyImpressMark => '진짜.';

  @override
  String streakGoalKept(int goal) {
    return '$goal일 연속: 목표 달성.';
  }

  @override
  String streakGoalToGo(int goal, int left) {
    return '목표는 $goal일 연속. $left일 남았어요.';
  }

  @override
  String get moreLikeThis => '이런 것 더';

  @override
  String moreOfSubject(String subject) {
    return '$subject 더';
  }

  @override
  String lessOfSubject(String subject) {
    return '$subject 덜';
  }

  @override
  String get notifPreTitle => '오늘의 다섯 장, 제시간에';

  @override
  String get notifPreLine => '하루 한 번, 당신을 기다리는 질문을 알려 드려요. 시간은 프로필에서 바꿀 수 있어요.';

  @override
  String get notifPreYes => '켜기';

  @override
  String get notifPreNotNow => '나중에';

  @override
  String placePillNear(String place) {
    return '$place 근처';
  }

  @override
  String placePillIn(String place) {
    return '$place';
  }

  @override
  String get newsAllOfToday => '오늘 전체';

  @override
  String get newsTodaysNews => '오늘의 뉴스';

  @override
  String get newsOverview => '개요';

  @override
  String get newsExplainSimply => '쉽게 설명';

  @override
  String get newsTwoSides => '두 입장';

  @override
  String get newsHowWeGotHere => '지금까지의 경과';

  @override
  String get newsListen => '듣기';

  @override
  String get newsListenAll => '모두 듣기';

  @override
  String newsMinutes(int n) {
    return '$n분';
  }

  @override
  String newsDeskToday(String desk) {
    return '오늘의 $desk';
  }

  @override
  String newsStories(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n개 기사',
    );
    return '$_temp0';
  }

  @override
  String get newsSeeAll => '모두 보기';

  @override
  String get newsLead => '톱';

  @override
  String get newsMoreLikeThis => '이런 기사 더 보기?';

  @override
  String get newsSourcesChecked => '모든 사실을 대조 확인';

  @override
  String get profileTipTitle => '나에게 맞게';

  @override
  String get profileTipLine =>
      '프로필에서 주제를 바꾸고, 키우고 싶은 스킬을 고르고, 알림 시간을 옮길 수 있어요.';

  @override
  String get profileTipOpen => '프로필 열기';

  @override
  String get profileTipLater => '나중에';

  @override
  String get profileTipEyebrow => '프로필에서';

  @override
  String get notifPreNow => '지금';

  @override
  String get profileTipShort => '모두 프로필에서 언제든 바꿀 수 있어요.';

  @override
  String get profileTipSubjects => '주제';

  @override
  String get profileTipSkills => '스킬';

  @override
  String get profileTipReminder => '알림';

  @override
  String get profileGuideTitle => '여기서 Astute를 맞춤 설정하세요';

  @override
  String get profileGuideLine => '주제와 스킬은 아래에, 알림은 톱니바퀴 안에 있어요.';

  @override
  String get profileGuideClose => '닫기';

  @override
  String get learnTitle => '배우기';

  @override
  String get learnLine => '10분부터 한 시간까지, 가진 시간에 맞춰 골라 보세요.';

  @override
  String get learnMiniTitle => '코스';

  @override
  String get learnMiniLine => '한 주제를 카드 10장으로, 쉬운 것부터.';

  @override
  String get learnMiniDuration => '10장 · 약 10분';

  @override
  String learnLevel(int n) {
    return '레벨 $n';
  }

  @override
  String get learnCoursesTitle => '코스';

  @override
  String get learnCoursesLine => '읽고, 듣고, 보는 긴 수업.';

  @override
  String learnCourseDuration(int n, int minutes) {
    return '수업 $n개 · $minutes분';
  }

  @override
  String get learnBooksTitle => '책';

  @override
  String get learnBooksLine => '책 한 권을 약 15분에.';

  @override
  String get learnBookDuration => '약 15분 · 읽거나 듣기';

  @override
  String get learnContinueCourse => '코스로 이어가기';

  @override
  String get learnSeeAll => '모두 보기';

  @override
  String get learnMiniKicker => '코스';

  @override
  String get learnCourseKicker => '이 주제의 코스';

  @override
  String coverMiniLabel(int n) {
    return '코스 · 카드 $n장';
  }

  @override
  String get coverCourseLabel => '코스';

  @override
  String signingInWithMethod(String method) {
    return '$method(으)로 로그인 중…';
  }

  @override
  String get signInVeilDone => '로그인되었어요';

  @override
  String get signInVeilLine => '기록을 안전하게 지키는 중';

  @override
  String get tfWhy => '이유';

  @override
  String get tfRightShort => '정답.';

  @override
  String tfWrongShort(String side) {
    return '답은 $side.';
  }

  @override
  String get fiveIntroHead => '다섯 문제. 다섯 주제. 점수 하나.';

  @override
  String get fiveIntroLine => '오늘은 모두에게 같은 다섯 문제. 답하고 확정한 뒤 내 위치를 확인하세요.';

  @override
  String get fiveIntroMinutes => '약 2분';

  @override
  String fiveIntroPoints(int max) {
    return '$max점';
  }

  @override
  String fiveIntroPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '지금까지 $n명 참여',
    );
    return '$_temp0';
  }

  @override
  String fiveIntroStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일 연속',
    );
    return '$_temp0';
  }

  @override
  String get fiveStart => '플레이';

  @override
  String fiveResume(int n, int total) {
    return '계속 · $n/$total';
  }

  @override
  String fiveVerdict(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      '0': '오늘은 어려운 다섯 문제였어요.',
      '1': '1개 정답. 내일 또 다섯 문제.',
      '2': '2개 정답. 나쁘지 않아요.',
      '3': '3개 정답. 탄탄해요.',
      '4': '4개 정답. 예리해요.',
      '5': '다섯 개 모두 정답. 완벽해요.',
      'other': '$right개 정답.',
    });
    return '$_temp0';
  }

  @override
  String get fiveReview => '다시 보기';

  @override
  String get fiveScore => '점수';

  @override
  String paywallFreeFirst(int n) {
    return '처음 $n장';
  }

  @override
  String get xwTitle => '오늘의 십자말풀이';

  @override
  String get xwTile => '십자말풀이';

  @override
  String get xwSkill => '기억';

  @override
  String get xwAsks => '오늘의 뉴스를 작은 판 위에.';

  @override
  String get xwRules =>
      '매일 아침 그날의 뉴스로 만드는 작은 십자말풀이. 모든 답은 기사 속 단어이고, 모든 힌트는 기사 속 문장입니다. 읽은 것이 얼마나 남는지 재어 봅니다.';

  @override
  String get xwHow => '답은 공백이나 악센트 없는 4~8자의 알파벳입니다.';

  @override
  String get xwMadeFrom => '출처 기사';

  @override
  String get xwEvergreen => '오늘은 뉴스가 적어, 변하지 않는 사실로 판을 만들었습니다.';

  @override
  String xwWordCount(int count) {
    return '$count개 단어';
  }

  @override
  String xwStoryCount(int count) {
    return '$count개 기사';
  }

  @override
  String get xwAcross => '가로';

  @override
  String get xwDown => '세로';

  @override
  String xwClueHead(int number, String direction) {
    return '$direction $number';
  }

  @override
  String get xwClues => '힌트';

  @override
  String get xwReveal => '보기';

  @override
  String get xwRevealHint => '한 글자·단어·전체 보기';

  @override
  String get xwDelete => '지우기';

  @override
  String get xwPrev => '이전 힌트';

  @override
  String get xwNext => '다음 힌트';

  @override
  String get xwCheck => '확인';

  @override
  String get xwCheckHint => '한 글자·단어·전체 확인';

  @override
  String get xwCheckLine => '틀린 글자에 표시가 붙어요. 답은 보이지 않아요.';

  @override
  String get xwRevealLine => '본 글자는 기록돼요.';

  @override
  String get xwThisLetter => '이 글자';

  @override
  String get xwThisWord => '이 단어';

  @override
  String get xwWholeGrid => '전체 퍼즐';

  @override
  String xwOff(int count) {
    return '거의 다 왔어요: $count글자가 틀렸어요.';
  }

  @override
  String xwCheckOff(int count) {
    return '$count글자가 틀렸어요.';
  }

  @override
  String get xwCheckFine => '지금까지 모두 맞아요.';

  @override
  String get xwCheckEmpty => '아직 확인할 글자가 없어요.';

  @override
  String xwChecked(int count) {
    return '틀린 글자 $count개를 짚어 줬어요.';
  }

  @override
  String get xwMarked => '틀림 표시';

  @override
  String xwSolved(String time) {
    return '$time 만에 완성';
  }

  @override
  String get xwClean => '모든 칸을 스스로.';

  @override
  String get xwFromNews => '모든 단어가 오늘의 뉴스에 있었어요.';

  @override
  String xwHelped(int count) {
    return '$count글자를 보고 완성.';
  }

  @override
  String get xwTime => '시간';

  @override
  String get xwShown => '본 글자';

  @override
  String get xwWords => '단어';

  @override
  String get xwStories => '이 판의 기사';

  @override
  String xwSquare(int row, int column, String letter) {
    return '$row행 $column열, $letter';
  }

  @override
  String get xwEmpty => '빈칸';

  @override
  String get newsWeek => '이번 주';

  @override
  String get newsWeekTitle => '이번 주 뉴스';

  @override
  String newsWeekInMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n분 만에 보는 이번 주',
    );
    return '$_temp0';
  }

  @override
  String newsWeekCount(int stories, int themes) {
    String _temp0 = intl.Intl.pluralLogic(
      themes,
      locale: localeName,
      other: '$themes개 주제',
    );
    String _temp1 = intl.Intl.pluralLogic(
      stories,
      locale: localeName,
      other: '기사 $stories개',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String newsWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '지금까지 $n일 치 뉴스',
    );
    return '$_temp0';
  }

  @override
  String get newsWeekListen => '브리핑 듣기';

  @override
  String get newsWeekIntro => '이번 주 뉴스입니다.';

  @override
  String get newsWeekOutro => '이번 주는 여기까지입니다. 더 알고 싶을 때 앱에서 모든 기사를 볼 수 있어요.';

  @override
  String get newsWeekEmptyTitle => '이번 주 요약은 아직 작성 중이에요';

  @override
  String get newsWeekEmptyBody =>
      '매일 아침 뉴스가 더해집니다. 하루이틀 뒤에 오면 한 주를 몇 분 만에 돌아볼 수 있어요.';

  @override
  String get newsWeekTop => '주요 뉴스';

  @override
  String get newsWeekOpen => '요약 읽기';

  @override
  String storyCardKind(int n) {
    return '스토리 · $n장면';
  }

  @override
  String get storyCardPlay => '눌러서 재생';

  @override
  String get todayCoverFull => '전체 화면';

  @override
  String get todayCoverStory => '스토리';

  @override
  String get todayCoverStart => '시작';

  @override
  String get todayCoverPlay => '재생';

  @override
  String get todayCoverHint => '전체 화면으로 열려요';

  @override
  String get todayFullContinue => '계속';

  @override
  String get playerPlaying => '재생 중';

  @override
  String get playerPreparing => '준비 중';

  @override
  String get playerPaused => '일시정지됨';

  @override
  String get playerContinueListening => '이어 듣기';

  @override
  String get playerPlayingFromQueue => '대기열에서 재생 중';

  @override
  String get playerPlayingFromCourse => '코스에서 재생 중';

  @override
  String get playerSpeed => '속도';

  @override
  String get playerSleep => '수면';

  @override
  String get sharpenCheckEyebrow => '적용하기';

  @override
  String get sharpenCheckRight => '정답';

  @override
  String get sharpenCheckNotQuite => '아쉬워요';

  @override
  String get sharpenExerciseEyebrow => '이번 주';

  @override
  String get sharpenExerciseTake => '해볼게요';

  @override
  String get sharpenExerciseTaken => '이번 주 목록에 있어요';

  @override
  String get sharpenExerciseDone => '완료로 표시';

  @override
  String get sharpenExerciseDoneSaid => '완료. 잘 지켰어요.';

  @override
  String get sharpenTakeawayTitle => '가져갈 한 줄';

  @override
  String get sharpenTakeawayLine => '한 줄을 고르거나 직접 써 보세요. 프로필에 남아요.';

  @override
  String get sharpenTakeawayHint => '내 말로';

  @override
  String get sharpenTakeawayKeep => '저장';

  @override
  String get sharpenTakeawayKept => '프로필에 저장됨';

  @override
  String sharpenReviewEyebrow(String title) {
    return '『$title』 다시 보기';
  }

  @override
  String get sharpenTakeawaysProfile => '가져간 한 줄';

  @override
  String paywallTrustLine(String date) {
    return '$date 전에 해지하면 요금이 청구되지 않아요';
  }

  @override
  String get paywallRemindNote => '무료 체험이 끝나기 2일 전에 알려 드려요';

  @override
  String get paywallGetTitle => '받게 되는 것';

  @override
  String get paywallFaqTitle => '자주 묻는 질문';

  @override
  String get paywallFaqIncludeQ => 'Astute+에는 무엇이 포함되나요?';

  @override
  String get paywallFaqIncludeA =>
      '당신을 위해 고른 다섯 장 모두. 한국어로 설명해 주는 AI 어시스턴트. 모든 코스. 한 권에 15분인 책을 읽거나 들어요. 어디서 틀리는지 알려 주는 주간 노트. 카드는 아직 영어예요.';

  @override
  String get paywallFaqRefundQ => '환불받을 수 있나요?';

  @override
  String get paywallFaqRefundA =>
      'iPhone에서는 Apple이 결정해요. Apple에 요청하세요. Android에서는 Google에 요청하거나 저희에게 알려 주세요.';

  @override
  String get paywallFaqForgetQ => '해지를 잊으면요?';

  @override
  String get paywallFaqForgetA =>
      'Astute 알림이 허용되어 있으면 무료 체험이 끝나기 2일 전에 알려 드려요. 그래도 결제되었다면 Apple이나 Google에 환불을 요청할 수 있어요.';

  @override
  String get paywallFaqCancelQ => '어떻게 해지하나요?';

  @override
  String get paywallFaqCancelA =>
      '언제든 스토어의 구독에서: iPhone은 설정에서 이름, 구독 순으로, Android는 Play 스토어의 결제 및 정기 결제에서. 앱에서는 프로필 → 설정 → 구독 관리에서도 가능해요.';

  @override
  String get paywallFaqBeginnerQ => '초보자도 괜찮나요?';

  @override
  String get paywallFaqBeginnerA =>
      '네. 카드는 내 수준에서 시작해 답에 따라 맞춰지고, 모든 카드에 설명이 있어요. 사전 지식은 필요 없어요.';

  @override
  String get paywallFaqMissQ => '하루를 놓치면요?';

  @override
  String get paywallFaqMissA =>
      '잃는 건 없어요. 읽은 날은 다시 열어 볼 수 있고 내일의 카드가 기다리고 있어요. 따라잡을 것도 없어요.';

  @override
  String get paywallReviewsTitle => '독자들의 이야기';

  @override
  String get paywallReviewSource => 'Google Play';

  @override
  String paywallReviewTranslated(String language) {
    return '$language에서 번역됨';
  }

  @override
  String get paywallLangItalian => '이탈리아어';

  @override
  String get paywallTlToday => '오늘';

  @override
  String get paywallTlTodayLine => '전체 이용: 모든 카드, 코스, 책';

  @override
  String get paywallTlRemindLine => '알려 드려요';

  @override
  String get paywallTlAlmostLine => '체험이 곧 끝나요';

  @override
  String get paywallTlStartLine => '24시간 전까지 해지하지 않으면 플랜이 시작돼요';

  @override
  String paywallHeroTitle(String month) {
    return '$month까지 더 예리하게';
  }

  @override
  String paywallHeroPlan(String subjects) {
    return '나의 플랜: $subjects · 하루 5장';
  }

  @override
  String get paywallHeroPlanPlain => '나의 플랜: 내 수준에 맞춘 하루 5장';

  @override
  String paywallFinishBy(String date) {
    return '$date까지 나의 여정 완주';
  }

  @override
  String get paywallBilledMonthly => '매월 결제';

  @override
  String paywallCancelBefore(String date) {
    return '$date 24시간 전까지 해지하면 무료';
  }

  @override
  String paywallTryFor(String price) {
    return '$price로 체험하기';
  }

  @override
  String get paywallContinue => '계속';

  @override
  String get paywallTrialHowTitle => '무료 체험은 이렇게 진행돼요';

  @override
  String get paywallCompareTitle => '무료 vs Astute+';

  @override
  String get paywallCompareFree => '무료';

  @override
  String get paywallCompareDaily => '하루 5장의 카드';

  @override
  String get paywallCompareWeekly => '이번 주의 책';

  @override
  String get libraryTitle => '라이브러리';

  @override
  String libraryBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '책 $n권',
    );
    return '$_temp0';
  }

  @override
  String get libraryMyList => '저장함';

  @override
  String get libraryStarted => '읽는 중';

  @override
  String get libraryFinished => '다 읽음';

  @override
  String get libraryEmptyMyList => '책 페이지에서 저장해 두고 나중에 읽어 보세요.';

  @override
  String get libraryEmptyStarted => '읽기 시작한 책이 여기에 표시됩니다.';

  @override
  String get libraryEmptyFinished => '끝까지 읽은 책이 여기에 표시됩니다.';

  @override
  String get libraryBrowseBooks => '책 둘러보기';

  @override
  String libraryProfileValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '목록에 책 $n권',
      zero: '내 책과 카드',
    );
    return '$_temp0';
  }

  @override
  String get bookAddToList => '내 목록에 저장';

  @override
  String get bookRemoveFromList => '내 목록에서 빼기';

  @override
  String get bookAddedToList => '목록에 저장됨';

  @override
  String get bookRemovedFromList => '목록에서 뺌';

  @override
  String sjKicker(String subject) {
    return '나의 $subject 여정';
  }

  @override
  String sjIdeasIn(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$subject에서 배운 아이디어',
    );
    return '$_temp0';
  }

  @override
  String get sjRight => '정답';

  @override
  String get sjThisWeek => '이번 주';

  @override
  String get sjToReview => '복습';

  @override
  String get sjWeeks => '최근 8주';

  @override
  String get sjWeeksLine => '주별로 배운 아이디어';

  @override
  String sjWeeksEmpty(String subject) {
    return '$subject 카드를 몇 장 읽으면 여기에 주별 기록이 채워져요.';
  }

  @override
  String sjLessons(int done, int total) {
    return '$total개 중 $done개 레슨';
  }

  @override
  String get sjContinue => '계속하기';

  @override
  String get sjFinished => '완독';

  @override
  String sjReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '복습할 아이디어 $n개',
    );
    return '$_temp0';
  }

  @override
  String get sjReviewLine => '잊기 전에 다시 답해 보세요.';

  @override
  String sjLockedTitle(String subject) {
    return '나의 $subject 여정 전체 보기';
  }

  @override
  String sjLockedLine(String subject) {
    return '길의 모든 단계, 정답률, 주별 기록, 잊기 전에 복습할 것까지. 모두 $subject에서.';
  }

  @override
  String get sjUnlock => 'Astute+로 잠금 해제';

  @override
  String coursesIndexLine(int subjects, int courses) {
    return '주제 $subjects개 · 코스 $courses개';
  }

  @override
  String coursesSubjectLine(int courses, int lessons) {
    return '코스 $courses개 · 수업 $lessons개';
  }

  @override
  String get voiceLimitEyebrow => '듣기';

  @override
  String get voiceLimitFreeTitle => '오늘의 무료 듣기는 여기까지예요';

  @override
  String get voiceLimitFreeBody =>
      '무료 플랜에서는 매일 뉴스와 수업 몇 개를 들을 수 있어요. Astute+로 계속 들어 보세요.';

  @override
  String get voiceLimitFreeAction => 'Astute+로 계속 듣기';

  @override
  String get voiceLimitNotNow => '나중에';

  @override
  String get voiceLimitPlusTitle => '오늘 정말 많이 들었어요';

  @override
  String voiceLimitPlusBody(String when) {
    return '듣기는 $when에 다시 열려요. 그동안 모든 내용을 읽을 수 있어요.';
  }

  @override
  String voiceLimitAtTime(String time) {
    return '$time';
  }

  @override
  String voiceLimitTomorrowAt(String time) {
    return '내일 $time';
  }

  @override
  String get voiceLimitOk => '확인';

  @override
  String get voiceUnavailableTitle => '지금은 듣기를 사용할 수 없어요';

  @override
  String get voiceUnavailableBody =>
      '잠시 후 다시 시도해 주세요. 그동안 모든 뉴스와 수업을 읽을 수 있어요.';

  @override
  String get voiceOfflineTitle => '지금 Astute에 연결할 수 없어요';

  @override
  String get voiceOfflineBody => '연결을 확인한 뒤 다시 재생을 눌러 주세요.';

  @override
  String get voiceTomorrowTitle => '듣기는 내일 다시 돼요';

  @override
  String get voiceTomorrowBody => '오늘 이 연결에서 많이 들었어요. 그동안 모든 뉴스와 수업을 읽을 수 있어요.';

  @override
  String get coursesEmptyTitle => '코스를 준비하고 있어요';

  @override
  String get coursesEmptyLine =>
      '읽고 들을 수 있는 긴 코스를 쓰고 있어요. 코스와 책은 지금 바로 볼 수 있어요.';

  @override
  String get lessonSources => '출처';

  @override
  String get lessonKindRead => '읽기';

  @override
  String get lessonKindListen => '듣기';

  @override
  String get lessonKindWatch => '보기';

  @override
  String coursesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '코스 $n개',
      one: '코스 1개',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '레슨 $n개',
      one: '레슨 1개',
    );
    return '$_temp0';
  }

  @override
  String partsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '파트 $n개',
      one: '파트 1개',
    );
    return '$_temp0';
  }

  @override
  String lessonsDoneOf(int done, int total) {
    return '레슨 $total개 중 $done개 완료';
  }

  @override
  String doneOf(int done, int total) {
    return '$total개 중 $done개 완료';
  }

  @override
  String hoursLabel(int h) {
    return '$h시간';
  }

  @override
  String hoursMinutesLabel(int h, int m) {
    return '$h시간 $m분';
  }

  @override
  String get courseStart => '코스 시작하기';

  @override
  String get courseStartAgain => '처음부터';

  @override
  String courseContinueLesson(int n) {
    return '계속하기 · 레슨 $n';
  }

  @override
  String get courseListenRest => '나머지 듣기';

  @override
  String get courseListenAll => '코스 듣기';

  @override
  String coursePart(int n) {
    return '파트 $n';
  }

  @override
  String lessonNumberA11y(String title, int n) {
    return '$title, 레슨 $n';
  }

  @override
  String get lessonDoneA11y => '완료';

  @override
  String get lessonLockedA11y => '잠김';

  @override
  String get lessonLockedFirst => '먼저 이전 레슨을 끝내세요.';

  @override
  String lessonOfTotal(int n, int total) {
    return '레슨 $n / $total';
  }

  @override
  String get lessonFinishCourse => '코스 마치기';

  @override
  String get lessonDoneNext => '완료, 다음';

  @override
  String get lessonListen => '이 레슨 듣기';

  @override
  String get audioForward15 => '15초 앞으로';

  @override
  String get renewCancelIos => '자동으로 갱신됩니다. 설정에서 언제든 해지할 수 있어요.';

  @override
  String get renewCancelAndroid => '자동으로 갱신됩니다. Google Play에서 언제든 해지할 수 있어요.';

  @override
  String learnForShelf(String skill) {
    return '배우고 싶은 것: $skill';
  }

  @override
  String get learnForLine => '배우고 싶은 것을 위한 카드.';

  @override
  String get libraryForYou => '추천';

  @override
  String get threePicked => '오늘 당신을 위해 골랐어요. 1분 정도.';

  @override
  String get slotTitle => '오늘의 픽';

  @override
  String get slotSame => '오늘은 모두에게 같아요.';

  @override
  String get slotPicked => '오늘 당신을 위해 골랐어요.';

  @override
  String get slotOpen => '열기';

  @override
  String get slotWatch => '보기';

  @override
  String slotHead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n문제. 점수는 하나.',
    );
    return '$_temp0';
  }

  @override
  String get messageHide => '이 메시지 숨기기';

  @override
  String get messageOpen => '열기';

  @override
  String get messageNotNow => '나중에';

  @override
  String get playerBack15 => '15초 뒤로';

  @override
  String get playerForward15 => '15초 앞으로';

  @override
  String get archiveSearchEvery => '모든 카드 검색';

  @override
  String get crowdTitle => '독자들의 답';

  @override
  String get crowdTodayTitle => '오늘 플레이어들의 답';

  @override
  String get crowdSidesTitle => '다른 사람들의 생각';

  @override
  String crowdRight(int pct) {
    return '$pct%가 맞혔어요';
  }

  @override
  String crowdAnswers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '답변 $count개',
    );
    return '$_temp0';
  }

  @override
  String crowdPlayers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '오늘 플레이어 $count명',
    );
    return '$_temp0';
  }

  @override
  String crowdFewSoFar(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '지금까지 $count명이 답했어요.',
    );
    return '$_temp0';
  }

  @override
  String crowdPct(int pct) {
    return '$pct%';
  }

  @override
  String get crowdYou => '나';

  @override
  String get crowdRightAnswer => '정답';

  @override
  String get crowdAnswerMark => '정답';

  @override
  String crowdMedian(String value) {
    return '중앙값: $value';
  }

  @override
  String crowdAverage(String value) {
    return '평균: $value';
  }

  @override
  String crowdSameSide(int pct) {
    return '$pct%가 같은 편';
  }

  @override
  String get crowdTooLow => '너무 낮음';

  @override
  String get crowdTooHigh => '너무 높음';

  @override
  String subjLevelNode(int n) {
    return '레벨 $n';
  }

  @override
  String subjLevelToNext(int n, int next) {
    return '레벨 $next까지 $n점';
  }

  @override
  String subjLevelRead(String subject) {
    return '$subject 읽기';
  }

  @override
  String get subjLevelDone => '완료';

  @override
  String subjLevelUpLine(String subject, int n) {
    return '$subject, 레벨 $n';
  }

  @override
  String subjLevelUpTitle(String tier) {
    return '이제 $tier 등급이에요.';
  }

  @override
  String get subjLevelUpGo => '계속';

  @override
  String get subjTier1 => '호기심';

  @override
  String get subjTier2 => '열정';

  @override
  String get subjTier3 => '전문가';

  @override
  String get subjTier4 => '학자';

  @override
  String get subjTier5 => '마스터';

  @override
  String cardLevelChip(int n) {
    return 'LV. $n';
  }

  @override
  String dayEndKicker(String day, int n) {
    return '$day · $n장';
  }

  @override
  String dayEndAll(String w, int n) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'three': '세 장을 모두 읽었어요.',
      'four': '네 장을 모두 읽었어요.',
      'five': '다섯 장을 모두 읽었어요.',
      'six': '여섯 장을 모두 읽었어요.',
      'other': '$n장을 모두 읽었어요.',
    });
    return '$_temp0';
  }

  @override
  String dayEndSome(int read, int n) {
    return '$n장 중 $read장을 읽었어요.';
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
      other: '$subject에서 $n점만 더',
    );
    return '$_temp0';
  }

  @override
  String dayEndNextTier(String tier) {
    return '$tier 등급이 돼요.';
  }

  @override
  String dayEndNextLevel(int n) {
    return '레벨 $n에 도달해요.';
  }

  @override
  String get dayEndGo => '내일 만나요';

  @override
  String get improvingKickerFirst => '첫 번째 주';

  @override
  String get improvingKicker => '최근 며칠';

  @override
  String improvingTitle(String subject) {
    return '$subject에서 더 잘 맞히고 있어요.';
  }

  @override
  String get improvingTitleAll => '더 잘 맞히고 있어요.';

  @override
  String get improvingOutOf => '/ 10';

  @override
  String improvingDelta(int n, String day) {
    return '$day요일부터 +$n';
  }

  @override
  String get improvingCaption => '최근 며칠간의 정답';

  @override
  String get improvingToday => '오늘';

  @override
  String get improvingAlso => '여기도';

  @override
  String improvingRowOutOf(int n) {
    return '$n / 10';
  }

  @override
  String get improvingGo => '계속';

  @override
  String get weekGoalKicker => '이번 주';

  @override
  String weekGoalTitle(String w) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'zero': '아직 하루도 없어요.',
      'one': '7일 중 하루.',
      'two': '7일 중 이틀.',
      'three': '7일 중 사흘.',
      'four': '7일 중 나흘.',
      'five': '7일 중 닷새.',
      'six': '7일 중 엿새.',
      'other': '7일을 모두 채웠어요.',
    });
    return '$_temp0';
  }

  @override
  String weekGoalNeed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n일만 더 하면 한 주가 채워져요.',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalFull => '이번 주 목표를 달성했어요.';

  @override
  String get weekGoalMissed => '이번 주는 채울 수 없어요. 월요일에 새로 시작해요.';

  @override
  String get weekGoalToday => '오늘';

  @override
  String weekGoalRun(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n주 연속 달성',
      zero: '아직 채운 주가 없어요',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalRunNext => '이번 주가 다음 차례가 될 수 있어요.';

  @override
  String weekGoalJollies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '프리즈 $n개. ',
      one: '프리즈 1개. ',
      zero: '아직 프리즈가 없어요. ',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalJollyHow => '하나마다 빠진 하루를 채워 줘요. 한 주를 채울 때마다 하나씩 받아요.';

  @override
  String get weekGoalGo => '계속';

  @override
  String weekGoalNudgeTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '내일부터 $n일이면 한 주가 채워져요',
      one: '한 주를 채우기까지 하루',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalNudgeBody => '내일은 카드 다섯 장이면 돼요.';

  @override
  String get journeyChapterWeekGoal => '이번 주 목표';

  @override
  String get journeyChapterLevels => '레벨';

  @override
  String get lessHintTitle => '관심 없나요?';

  @override
  String lessHintBody(String subject) {
    return '아래로 끌어내리세요. 내일부터 $subject 카드가 줄어요.';
  }

  @override
  String get lessHintOk => '알겠어요';

  @override
  String lessToast(String subject) {
    return '$subject 카드 줄이기';
  }

  @override
  String get lessToastWhen => '내일부터';

  @override
  String understoodLess(String subject) {
    return '$subject 줄이기.';
  }

  @override
  String understoodMonth(int after, int before) {
    return '내일부터 한 달에 $before장 대신 약 $after장. 빈자리는 다른 주제가 채워요.';
  }

  @override
  String get understoodOk => '좋아요';

  @override
  String get understoodChange => '믹스 바꾸기';

  @override
  String get suggestEyebrow => '이번 주';

  @override
  String suggestLine(int n, String genre) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$genre 카드 $n장을 끝까지 읽었어요.',
    );
    return '$_temp0';
  }

  @override
  String suggestMore(String genre) {
    return '$genre 더 보기';
  }

  @override
  String get suggestNo => '괜찮아요';

  @override
  String suggestDone(String genre) {
    return '내일부터 $genre이 늘어요';
  }

  @override
  String get skillsHubTitle => '스킬';

  @override
  String get skillsHubLine => '아는 것보다, 할 수 있는 것.';

  @override
  String get skillsHubTop => '가장 강한 스킬';

  @override
  String skillsHubWeek(String n) {
    return '이번 주 $n';
  }

  @override
  String get skillsHubPick => '훈련할 것 고르기';

  @override
  String get skillMoves => '훈련하는 것';

  @override
  String skillMoveRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n장 읽음',
      zero: '아직 시작 전',
    );
    return '$_temp0';
  }

  @override
  String get skillCards => '카드';

  @override
  String get skillBooks => '훈련을 위한 책';

  @override
  String get skillBooksStart => '여기서 시작';

  @override
  String get skillTodayDone => '오늘의 훈련을 마쳤어요.';

  @override
  String get skillTodayMore => '계속 훈련하기';

  @override
  String get skillMoveNew => '아직 안 해봤어요';

  @override
  String get skillTrain => '5분 훈련';

  @override
  String get areaCanDo => '할 수 있게 될 것';

  @override
  String get areaContinue => '길 계속 걷기';

  @override
  String get areaStart => '길 시작하기';

  @override
  String get areaStepDone => '완료';

  @override
  String get firstPairsTitle => '어느 쪽을 열어 볼까요?';

  @override
  String get firstPairsBody => '끌리는 쪽을 누르세요. 네 번이면 됩니다.';

  @override
  String get firstPairsNeither => '둘 다 아니에요';

  @override
  String get firstMirrorTitle => '당신에 대해 알게 된 것';

  @override
  String firstMirrorLoves(String subjects) {
    return '끌리는 주제: $subjects';
  }

  @override
  String get firstMirrorOpen => '무엇이든 좋다고 하셨으니 폭넓게 시작할게요.';

  @override
  String get firstMirrorToday => '오늘의 다섯 장은 여기서 출발합니다. 읽을수록 당신에게 가까워져요.';

  @override
  String get firstMirrorWhen => '내일은 언제가 좋을까요?';

  @override
  String get firstMirrorFix => '제가 아니에요. 고치기';

  @override
  String get skillsPickLine => '더 잘하고 싶은 것을 골라요.';

  @override
  String get sixthMore => '다섯 장이 끝이 아니에요.';

  @override
  String get sixthMoreLine => '탐색에서 새로운 카드와 책이 기다려요.';

  @override
  String get goalsTitle => '코스';

  @override
  String get goalsLine => '목표는 하나, 한 걸음씩.';

  @override
  String goalStep(int n) {
    return '$n단계';
  }

  @override
  String get goalFirst => '지금 어디쯤인가요?';

  @override
  String get goalFirstLine => '시작 전 질문 세 개';

  @override
  String get goalProve => '증명해 보세요';

  @override
  String get goalProveLine => '새 질문, 도움 없이';

  @override
  String get goalStart => '시작';

  @override
  String get goalGoOn => '계속';

  @override
  String get goalUnlock => '모든 코스 잠금 해제';

  @override
  String get goalFreeLine => '처음 시작한 코스는 끝까지 무료예요.';

  @override
  String goalScore(int n, int m) {
    return '$m개 중 $n개';
  }

  @override
  String get goalBefore => '이전';

  @override
  String get goalNow => '지금';

  @override
  String get goalNotYet => '아직이에요.';

  @override
  String get goalNotYetLine => '단계를 다시 보고 새 질문에 도전하세요.';

  @override
  String get goalAgain => '다시 보기';

  @override
  String get goalNext => '다음 코스 고르기';

  @override
  String get goalReached => '목표 달성';

  @override
  String get goalSaid => '처음 고른 답';

  @override
  String get goalTry => '해 보기';

  @override
  String get goalLater => '일주일 뒤';

  @override
  String get goalLaterLine => '몸에 남았는지 확인해요';

  @override
  String get goalKept => '몸에 남았어요.';

  @override
  String get hardTitle => '대부분이 틀려요';

  @override
  String get hardLine => '당신은요?';

  @override
  String get hardRight => '정답률';

  @override
  String get journeySaySure => '답할 때의 확신';

  @override
  String get journeyAreRight => '실제 정답률';

  @override
  String get newsAsk => '이 뉴스에 대해 묻기';

  @override
  String get newsAskMatters => '왜 중요할까?';

  @override
  String get newsAskNext => '이제 어떻게 될까?';

  @override
  String get newsAskMe => '나에겐 뭐가 달라질까?';

  @override
  String get newsAskMore => '더 물어보기…';

  @override
  String get newsAskNote => 'AI가 쓴 답변이에요. 틀릴 수 있어요.';

  @override
  String lessonUpNext(int n, int total) {
    return '다음 · 레슨 $n / $total';
  }

  @override
  String firstDayOfGoal(String n, String goal) {
    return '$n / $goal';
  }

  @override
  String get aiWordsTitle => 'Claude에게 보내도 될까요?';

  @override
  String get aiWordsBody =>
      '쓰신 내용은 이름 없이 Anthropic의 AI, Claude에게 전달돼요. 주간 노트에는 한 주의 숫자도 함께 가요. 언제든 프로필 → 설정에서 바꿀 수 있어요.';

  @override
  String get aiWordsYes => '네, 보낼게요';

  @override
  String get aiWordsRow => 'AI에게 하는 질문';

  @override
  String get aiWordsRowLine =>
      '어시스턴트에게 쓴 내용과 주간 노트를 위한 숫자는 Anthropic의 AI, Claude에게 전달돼요. 이름은 보내지 않아요.';

  @override
  String get perkListenTitle => '읽는 대신 들어요';

  @override
  String get perkListenLine => '오늘의 다섯 장과 책을 영어로 읽어 줘요. 화면이 잠겨 있어도요.';

  @override
  String paywallFiveDiff(int n) {
    return '무료에서는 5장 중 $n장이 맞춤이에요. Astute+는 5장 모두.';
  }

  @override
  String get paywallListenTitle => '다섯 장 모두,\n매일 들어요.';

  @override
  String get paywallListenMark => '다섯 장 모두,';

  @override
  String get paywallListenLine => '무료는 그날의 첫 장만. Astute+는 다섯 장 모두와 책까지.';

  @override
  String get paywallAskTitle => '어떤 카드든,\n설명과 함께.';

  @override
  String get paywallAskMark => '설명과 함께.';

  @override
  String get paywallAskLine => 'AI가 답해요. 쉬운 말로, 양쪽에서, 직접 한 질문에도.';

  @override
  String get paywallBooksTitle => '모든 책을,\n15분에.';

  @override
  String get paywallBooksMark => '15분에.';

  @override
  String get paywallBooksLine => '무료는 이번 주의 책. Astute+는 모두, 읽거나 들어요.';

  @override
  String get restoreShort => '복원';

  @override
  String get termsShort => '약관';

  @override
  String get privacyShort => '개인정보';

  @override
  String get playerOptions => '더보기';

  @override
  String get playerAtEnd => '끝까지';

  @override
  String get playerAtTheEnd => '끝나면 멈춤';

  @override
  String get playerQueue => '목록';

  @override
  String get playerUpNext => '다음에 재생';

  @override
  String get playerNothingNext => '다음은 없어요';

  @override
  String playerItems(int n) {
    return '$n개';
  }

  @override
  String get playerAutoplay => '자동 재생';

  @override
  String get playerPlayNow => '지금 재생';

  @override
  String get playerPlayNext => '다음에 재생';

  @override
  String get playerRemove => '목록에서 빼기';

  @override
  String get playerRestart => '처음부터 재생';

  @override
  String get playerQueueEmpty => '‘다음에 재생’으로 레슨을 추가하세요.';

  @override
  String get playerCourseEnds => '코스는 여기서 끝나요.';

  @override
  String get playerStarted => '듣던 중';

  @override
  String get playerSleepTimer => '취침 타이머';

  @override
  String playerStopsIn(String time) {
    return '$time 뒤 멈춤';
  }

  @override
  String get playerSleepLine => '서서히 멈추고, 듣던 곳부터 이어 들어요.';

  @override
  String get playerSleepOff => '꺼짐';

  @override
  String get playerSleepTurnOff => '끄기';

  @override
  String get playerMinUnit => '분';

  @override
  String get playerHourUnit => '시간';

  @override
  String playerMinutesSaid(int n) {
    return '$n분';
  }

  @override
  String get playerHourSaid => '1시간';

  @override
  String get playerEndLesson => '이 레슨이 끝날 때';

  @override
  String get playerEndPart => '이 파트가 끝날 때';

  @override
  String get playerEndPartShort => '끝까지';

  @override
  String playerLessonIn(int n, String course) {
    return '레슨 $n · $course';
  }

  @override
  String get courseInProgress => '진행 중';

  @override
  String get cardHint => '힌트';

  @override
  String get recordShareTitle => '내 기록 공유';

  @override
  String get recordSharePrivate => '내 답은 나만 볼 수 있어요';

  @override
  String get recordCardHead => '나의 기록';

  @override
  String recordSaid(String pct) {
    return '내가 확신한 정도 $pct';
  }

  @override
  String recordRight(String pct) {
    return '실제로 맞힌 비율 $pct';
  }

  @override
  String recordEven(int n) {
    return '오차 $n포인트 이내';
  }

  @override
  String recordOver(int n) {
    return '$n포인트 과신';
  }

  @override
  String recordUnder(int n) {
    return '$n포인트 과소평가';
  }

  @override
  String recordCalls(int n) {
    return '답 $n개';
  }

  @override
  String recordMissing(String what) {
    return '아직 어려운 것: $what';
  }

  @override
  String recordShareWords(String calls, int said, int right, String verdict) {
    return '나의 판단력, $calls로 측정:\n\n내가 확신한 정도 $said%.\n실제로 맞힌 비율 $right%.\n$verdict.\n\n당신은 얼마나 가까울까요?';
  }

  @override
  String get notifyDailyName => '오늘의 카드';

  @override
  String get notifyDailyLine => '다섯 장이 준비됐다는 알림.';

  @override
  String get notifyVoiceName => '소리로 듣는 레슨';

  @override
  String get notifyVoiceLine => '재생 중인 내용과 조작 버튼.';

  @override
  String get firstDaysTitle => '첫 며칠';

  @override
  String get firstDaysBest => '지금까지의 베스트 카드';

  @override
  String get firstOfferPlusLineAi =>
      '다섯 장 모두 당신에게 맞춰, 모든 코스, 15분에 읽는 책, 그리고 모든 카드에 어시스턴트.';

  @override
  String get skillsAskLine => '탐색에 맞는 카드와 책이 준비돼요. 프로필에서 언제든 바꿀 수 있어요.';

  @override
  String get sixthCourseFree => '첫 코스는 무료예요.';

  @override
  String get settingsTitle => '설정';

  @override
  String pathChapterOf(int n, int total) {
    return '$total장 중 $n장';
  }

  @override
  String pathStepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n단계');
    return '$_temp0';
  }

  @override
  String pathMoreSteps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n단계 더',
    );
    return '$_temp0';
  }

  @override
  String pathQuestionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '질문 $n개',
    );
    return '$_temp0';
  }

  @override
  String get pathCheck => '스스로 확인하기';

  @override
  String get pathWalked => '이 길을 끝까지 걸었어요.';

  @override
  String get pathFreeNote => '모든 길의 첫 단계는 무료예요.';

  @override
  String get pathOpenAll => '모든 길 열기';

  @override
  String get pathStepDone => '단계를 마쳤어요.';

  @override
  String get pathChapterDone => '장을 마쳤어요.';

  @override
  String get pathBack => '길로 돌아가기';

  @override
  String pathStepMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '이 단계에 카드 $n장 더',
    );
    return '$_temp0';
  }

  @override
  String get pathStepMoreLine => 'Astute+라면 모든 길이 첫 단계부터 마지막까지 열려요.';

  @override
  String get pathCheckAll => '전부 기억하고 있어요.';

  @override
  String get pathCheckMost => '대부분 기억하고 있어요.';

  @override
  String get pathCheckSome => '조금 잊어버렸어요. 장을 다시 읽고 다른 질문에 도전해 보세요.';

  @override
  String get pathCheckAgain => '다른 질문 풀기';

  @override
  String get yourPaths => '나의 길';

  @override
  String get everyPath => '모든 길';

  @override
  String get booksAndCourses => '책과 코스';

  @override
  String get craftingFive => '첫 다섯 장을 고르는 중…';

  @override
  String get giftEndRight => '정답';

  @override
  String giftEndSubjects(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '주제');
    return '$_temp0';
  }

  @override
  String get giftLossBooks => '무료는 이번 주의 책과 첫 코스예요. 나머지는 Astute+에만 있어요.';

  @override
  String get topTenTitle => 'Astute의 톱 10';

  @override
  String get topTenLine => '친구에게 가장 먼저 보여 주고 싶은 열 장.';

  @override
  String get topTenLineMonday => '친구에게 보여 주고 싶은 열 장. 매주 월요일 새로.';

  @override
  String get topTenAllRead => '열 장 모두 읽었어요.';

  @override
  String get topTenAllReadMonday => '열 장 모두 읽었어요. 월요일에 새 열 장이 와요.';

  @override
  String dailyTomorrow(String what) {
    return '내일: $what';
  }

  @override
  String pathFirst(String step) {
    return '먼저 ‘$step’부터예요.';
  }

  @override
  String get pathFirstLine =>
      '무료 요금제에서는 앞 단계를 마치면 다음 단계가 열려요. Astute+라면 건너뛸 수 있어요.';

  @override
  String get pathSkipAhead => 'Astute+로 건너뛰기';

  @override
  String get booksOfTheWeek => '이번 주의 책';

  @override
  String get booksNewMonday => '매주 월요일 새로 공개';

  @override
  String threeGotWrong(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$of명 중 $said명이 틀렸어요',
      zero: '다른 사람들도 모두 맞혔어요',
    );
    return '$_temp0';
  }

  @override
  String threeGotWrongToo(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$of명 중 $said명도 틀렸어요',
      zero: '다른 사람들은 모두 맞혔어요',
    );
    return '$_temp0';
  }

  @override
  String threeCloserThan(int beaten, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      beaten,
      locale: localeName,
      other: '$of명 중 $said명보다 가까웠어요',
      zero: '다른 사람들이 더 가까웠어요',
    );
    return '$_temp0';
  }

  @override
  String get threeAmongFirst => '오늘 가장 먼저 답한 사람 중 하나예요';

  @override
  String get widgetStreakTitle => '연속 일수';

  @override
  String get nudgeAnswerTitle => '정답이 나왔어요';

  @override
  String get trialEndEyebrow => '무료 이용 기간이 끝났어요';

  @override
  String courseNextIn(String subject) {
    return '$subject, 다음 코스';
  }

  @override
  String get courseAnother => '다른 코스 고르기';

  @override
  String get pathLabel => '길';

  @override
  String chaptersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '총 $n장',
    );
    return '$_temp0';
  }

  @override
  String pathStepOf(int at, int of) {
    return '$at/$of단계';
  }

  @override
  String get pathNextStep => '다음 단계';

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
  String get startReadySilent => '꺼짐';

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
  String get pathWhole => '길 전체 보기';

  @override
  String get pathWhereYouAre => '지금 있는 곳으로 돌아가기';

  @override
  String get pathNextTopic => '다음 주제';

  @override
  String pathTopicOf(int n, int total) {
    return '주제 $n/$total';
  }

  @override
  String get lessonDraft => '이 레슨은 아직 쓰는 중이에요.';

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
