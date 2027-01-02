// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appName => 'Astute';

  @override
  String get plusName => 'Astute+';

  @override
  String get tabToday => '今日';

  @override
  String get tabExplore => '探す';

  @override
  String get tabProfile => 'プロフィール';

  @override
  String couldNotSignInCarryOn(String label) {
    return '$labelでログインできませんでした。アカウントなしで続けられます。';
  }

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日',
      one: '1日',
    );
    return '$_temp0';
  }

  @override
  String get freezeKeptStreak => 'フリーズが連続記録を守りました';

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
    return '$n日目';
  }

  @override
  String shelfEyebrow(String word) {
    return '今日の$word枚';
  }

  @override
  String get tapToFlip => 'タップでめくる';

  @override
  String get shareThisCard => 'このカードを共有';

  @override
  String get removeFromSaved => '保存から外す';

  @override
  String get saveThisPill => 'このカードを保存';

  @override
  String get shareThisPill => 'このカードを共有';

  @override
  String get share => '共有';

  @override
  String cardOf(int k, int n) {
    return '$n枚中$k枚目';
  }

  @override
  String tomorrowsFiveOpenIn(String when) {
    return '明日の5枚 · あと$when';
  }

  @override
  String topicOpensTomorrow(String topic, String when) {
    return '明日は$topicから · あと$when';
  }

  @override
  String get exploreTodaysBest => '今日のベストを見る';

  @override
  String magicUnlock(int days) {
    return '$days日間無料で試す';
  }

  @override
  String get getPlus => 'Astute+にする';

  @override
  String nothingInYet(String subject) {
    return '$subjectにはまだ何もありません。';
  }

  @override
  String get here => 'このセクション';

  @override
  String get todaysShelf => '今日の棚';

  @override
  String get sameForEveryone => 'みんな同じ、今日だけ';

  @override
  String becauseSitsAtFull(String name) {
    return '$nameが最大だから';
  }

  @override
  String get olderFromTurnedUp => 'あなたが上げた分野の古いカード';

  @override
  String moreOn(String name) {
    return '$nameをもっと';
  }

  @override
  String get subjectReadMost => 'いちばん読んだ分野';

  @override
  String monthOf(String name) {
    return '$nameのひと月';
  }

  @override
  String get somewhereToStart => '今日ではない出発点';

  @override
  String get searchEveryCard => 'すべてのカードを検索';

  @override
  String nothingForYet(String query) {
    return '「$query」に該当するものはまだありません。';
  }

  @override
  String matching(int n) {
    return '$n件';
  }

  @override
  String get all => 'すべて';

  @override
  String get theArchive => 'アーカイブ';

  @override
  String results(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n件',
      one: '1件',
    );
    return '$_temp0';
  }

  @override
  String cardsTapADay(int n) {
    return '$n枚のカード。日付をタップで開きます。';
  }

  @override
  String get whatYouHaveCovered => 'これまでに読んだ範囲';

  @override
  String searchNCards(int n) {
    return '$n枚から検索';
  }

  @override
  String get cancel => 'キャンセル';

  @override
  String nCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n枚',
      one: '1枚',
    );
    return '$_temp0';
  }

  @override
  String get yesterday => '昨日';

  @override
  String get noPillsMatchFilter => 'この絞り込みに合うカードはまだありません。';

  @override
  String nothingForTryTopic(String query) {
    return '「$query」は見つかりません。分野で試してみてください。';
  }

  @override
  String get saved => '保存済み';

  @override
  String get removedFromSaved => '保存から外しました。';

  @override
  String get undo => '元に戻す';

  @override
  String get nothingKeptYet => 'まだ何も保存していません';

  @override
  String nInTopic(int n, String topic) {
    return '$topicに$n枚';
  }

  @override
  String get keepTheOnesYoullUse => '本当に使うものだけを残す';

  @override
  String get backToTodaysFive => '今日の5枚に戻る';

  @override
  String get archive => 'アーカイブ';

  @override
  String get yourWeek => '今週のあなた';

  @override
  String get nothingThisWeekYet => '今週はまだ何もありません。5枚で始まります。';

  @override
  String keptDaysOfSeven(int days) {
    return '達成 — 7日中$days日。';
  }

  @override
  String daysOfSevenFiveKeeps(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '7日中$days日。',
      one: '7日中1日。',
    );
    return '${_temp0}5日で今週は達成です。';
  }

  @override
  String get howSureAgainstHowRight => '自信の高さと、正解率';

  @override
  String get sureAndWrong => '自信があって、間違えた';

  @override
  String get worthGoingBackTo =>
      '見直す価値のあるカード。自信があったことを間違えるのは、自分が本当に何を信じているかを知る唯一の安上がりな方法です。';

  @override
  String get whereThisIsGoing => 'この先';

  @override
  String ofNRight(int n) {
    return '$n問中正解';
  }

  @override
  String get sayHowSureOnMore => 'あと数問、自信の度合いを答えると、その自信にどれだけの価値があるかアプリが教えます。';

  @override
  String confidenceOff(int gap) {
    return 'あなたの自信は、実際に知っていたことから$gapポイントずれていました。';
  }

  @override
  String confidenceClosing(int gap, int before) {
    return '自信のずれは$gapポイント、先週は$before。差は縮まっています。';
  }

  @override
  String confidenceOpened(int gap, int before) {
    return '自信のずれは$gapポイント、先週は$before。差は広がりました。';
  }

  @override
  String nextRung(String name) {
    return '次：$name';
  }

  @override
  String youSaidPercentSure(int n) {
    return '自信$n%と答えた';
  }

  @override
  String rungName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': '1日目',
      'reading': '読む',
      'answering': '答える',
      'saying_how_sure': '自信を言う',
      'calibrated': '較正済み',
      'holding': '定着',
      'sharp': '鋭い',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String rungClaim(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'day_one': '誰もがここから始めます。',
      'reading': '習慣が始まりました。',
      'answering': 'カードをめくる前に答えを決めています。',
      'saying_how_sure': '知っていると思うことに数字をつけています。',
      'calibrated': '知っていると言うことを、本当に知っています。',
      'holding': '数週間たっても残っています。',
      'sharp': '必要なときに自信を持ち、自信のあるときに正しい。',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String stepRead(int n) {
    return 'あと$n枚読む';
  }

  @override
  String stepAnswer(int n) {
    return 'あと$n枚答える';
  }

  @override
  String stepJudge(int n) {
    return 'あと$n回、自信の度合いを添えて答える';
  }

  @override
  String stepHold(int n) {
    return 'あと$n枚定着させる';
  }

  @override
  String stepGap(int gap, int target) {
    return '自信のずれは$gapポイント — $targetまで縮めれば到達';
  }

  @override
  String stepBeforeJudged(int n) {
    return 'アプリが自信を判定するまで、あと$n回の回答';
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
      'curiosity': '好奇心',
      'observation': '観察力',
      'method': '論理',
      'judgement': '判断力',
      'insight': '洞察力',
      'discernment': '見識',
      'acumen': '慧眼',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String get levelUpTitle => '新しいレベル';

  @override
  String levelUpGain(String skill, String n) {
    return '今週いちばん伸びたのは$skill：$n';
  }

  @override
  String levelUpAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'これまでの回答数：$n',
    );
    return '$_temp0';
  }

  @override
  String get levelLabel => 'レベル';

  @override
  String levelPointsTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '「$level」まであと$nポイント',
    );
    return '$_temp0';
  }

  @override
  String levelAnswersTo(int n, String level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '「$level」まであと$n問',
    );
    return '$_temp0';
  }

  @override
  String get levelTop => '最高レベル';

  @override
  String get levelShareTitle => 'レベルをシェア';

  @override
  String get signOutQuestion => 'ログアウトしますか？';

  @override
  String get signOutBody => '連続記録、保存したカード、記録はアカウントに残ります。この端末からは消去されます。';

  @override
  String get deleteAccount => 'アカウントを削除';

  @override
  String get deletingAccount => 'アカウントを削除しています…';

  @override
  String get deleteAccountQuestion => 'アカウントを削除しますか？';

  @override
  String deleteAccountBody(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'サブスクリプションは App Store の設定で管理してください。',
      'google': 'サブスクリプションは Google Play の「お支払いと定期購入」で管理してください。',
      'other': 'サブスクリプションは購入したストアで管理してください。',
    });
    return 'アカウントとそのバックアップが完全に削除され、この端末は最初からやり直しになります。Astute+ は解約されません。$_temp0';
  }

  @override
  String get deleteAccountConfirm => '完全に削除';

  @override
  String get accountDeleted => 'アカウントを削除しました。';

  @override
  String get couldNotDeleteAccount => 'アカウントを削除できませんでした。少し待ってからもう一度お試しください。';

  @override
  String get signOut => 'ログアウト';

  @override
  String get signedInRecordOnAccount => 'ログインしました。連続記録と記録はアカウントに保存されています。';

  @override
  String couldNotSignInWith(String label) {
    return '$labelでログインできませんでした。';
  }

  @override
  String get signInNotAvailableBuild => 'このビルドではログインできません。';

  @override
  String get startOverQuestion => '最初からやり直しますか？';

  @override
  String get startOverBody =>
      'この端末のすべて（連続記録、保存したカード、回答、判断の記録、分野、プラン）を消去し、イントロを再表示します。';

  @override
  String get wipeIt => '消去';

  @override
  String get yourRecord => 'あなたの記録';

  @override
  String get profileTodayFive => '今日の5枚';

  @override
  String profileTodayOf(int read, int of) {
    return '$of枚中$read枚';
  }

  @override
  String profileTodayToRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'あと$n枚',
    );
    return '$_temp0';
  }

  @override
  String get profileJourneyScores => 'すべてのスコアを、週ごとに';

  @override
  String profileInARowLabel(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '日連続');
    return '$_temp0';
  }

  @override
  String get profileWeekTitle => '過去7日間';

  @override
  String profileWeekPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'ポイント');
    return '$_temp0';
  }

  @override
  String get appearance => '外観';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeSystem => 'システム';

  @override
  String get yourTopics => 'あなたの分野';

  @override
  String get edit => '編集';

  @override
  String get howWellYouKnowYourself => '自分をどれだけ知っているか';

  @override
  String get journeyButtonLine => 'あなたのレベル、何度も見逃している手、問いで振り返る一週間';

  @override
  String get isTheGapClosing => '差は縮まっている？';

  @override
  String get movesYouKeepMissing => '何度も見逃している手';

  @override
  String get dailyNudge => '毎日の通知';

  @override
  String everyDayAt(String time) {
    return '毎日$time';
  }

  @override
  String get yourFivePillsBeforeCoffee => '最初のコーヒーの前に、5枚のカードを。';

  @override
  String get browserOnlySpeaksOpen => 'ブラウザは開いている間しか話せないので、これにはスマホ版が必要です。';

  @override
  String get nudgeOff => '通知オフ。';

  @override
  String nudgeOnEveryDayAt(String time) {
    return '通知オン、毎日$time。';
  }

  @override
  String get nudgeOnSystemSaidNo =>
      '通知はオンですが、システムに拒否されました。設定でAstuteの通知を許可してください。';

  @override
  String get nudgeOnNeedsPhone => '通知オン。届けるにはスマホ版が必要です。';

  @override
  String savedN(int n) {
    return '保存済み · $n';
  }

  @override
  String get yourCards => 'あなたのカード';

  @override
  String get emptyLikedHint => '気に入ったカードを長押し';

  @override
  String get emptySavedHint => 'カードのブックマークをタップ';

  @override
  String get lastSevenDays => '過去7日間';

  @override
  String get accountSection => 'アカウント';

  @override
  String get aboutSection => 'このアプリについて';

  @override
  String get manageSubscription => 'サブスクリプションを管理';

  @override
  String get howPillsAreWritten => 'カードはこうして書いています';

  @override
  String get howTitle => 'ここにあるカードは、すべてAIモデルが書いています。';

  @override
  String get howIntro => 'あとで気づかれるより、最初に伝えたいと考えています。カードがあなたに届くまでの流れです。';

  @override
  String get howStep1Title => 'AIで書く';

  @override
  String get howStep1Line =>
      'どのカードもひとつの方針で書かれます。問う価値のある問い、理由を語る答え、そして繰り返し使える一手。';

  @override
  String get howStep2Title => '出典つきで、批評役が読む';

  @override
  String get howStep2Line =>
      'どのカードも事実の出典を示し、4枚に3枚はワンタップで原典を開けるので、自分で確かめられます。ほとんどは批評役の別のモデルが読み、確認できなかったものは人が確認するリストに入ります。そのリストはまだ空ではありません。';

  @override
  String get howStep3Title => '毎朝、5枚を配る';

  @override
  String get howStep3Line =>
      '選んだ分野から、まだ読んでいないカードを。正解したカードは、身についたか確かめるために後でもう一度出てきます。';

  @override
  String get howStep4Title => '読者が正しさを保つ';

  @override
  String get howStep4Line => '十分な数の読者が誤りだと言ったカードは、人が確認するまで配られなくなります。';

  @override
  String get howReportTitle => '間違いを見つけましたか？';

  @override
  String get howReportLine => 'カードの出典の横にある旗をタップして報告できます。';

  @override
  String get howFoot => '報告はすべて読んでいます。カードを弁護するより、直すほうを選びます。';

  @override
  String get howCoverCredit => '本の表紙は Open Library より。© 各出版社';

  @override
  String get signingIn => 'ログイン中…';

  @override
  String get signInWithApple => 'Appleでログイン';

  @override
  String get signInWithGoogle => 'Googleでログイン';

  @override
  String acrossNAnswersHowSure(int n) {
    return '$n回の回答で自信の度合いを答えました。結果はこうでした。';
  }

  @override
  String get perfectlyCalibratedLine => '完璧に較正された人は、「70%」と言ったときに70%の確率で正解します。';

  @override
  String get notEnoughAnswersYet => 'まだ回答が足りません';

  @override
  String get confidenceMatchesAccuracy => '自信と正解率が一致しています';

  @override
  String overconfidentBy(int points) {
    return '$pointsポイント自信過剰です';
  }

  @override
  String underconfidentBy(int points) {
    return '$pointsポイント自信不足です';
  }

  @override
  String saidPercent(int n) {
    return '回答$n%';
  }

  @override
  String rightPercentOf(int pct, int right, int count) {
    return '正解$pct%（$count問中$right問）';
  }

  @override
  String moreOfThisToCome(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'この文脈があと$nつ',
      one: 'この文脈があと1つ',
    );
    return '$_temp0';
  }

  @override
  String get seeEveryPrincipleWithPlus => 'Astute plusですべての原則を見る';

  @override
  String moreBeingTracked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'あと$nつ追跡中',
      one: 'あと1つ追跡中',
    );
    return '$_temp0';
  }

  @override
  String get shareMyRecord => '記録を共有';

  @override
  String lastCallsAgainstFirst(int n) {
    return '最近$n回の判断と、最初の$n回';
  }

  @override
  String closedByPoints(int n) {
    return '$nポイント縮小';
  }

  @override
  String openedByPoints(int n) {
    return '$nポイント拡大';
  }

  @override
  String get holdingSteady => '横ばい';

  @override
  String get measurementRunningPlus => '計測は進行中です。Astute+がどちらに向かっているかを示します。';

  @override
  String firstN(int n) {
    return '最初の$n回';
  }

  @override
  String lastN(int n) {
    return '最近の$n回';
  }

  @override
  String get trackingMoreClosely => '自信が以前より正解率に近づいています。';

  @override
  String get distanceHasGrown => '差が広がりました。答える前に少しゆっくり考える価値があります。';

  @override
  String get noRealMovementYet => 'まだ目立った変化はありません。数日ではなく数週間かかります。';

  @override
  String get seeWhichWay => '方向を見る';

  @override
  String get spotOn => 'ぴったり';

  @override
  String pointsOver(int n) {
    return '$n上';
  }

  @override
  String pointsUnder(int n) {
    return '$n下';
  }

  @override
  String get plusNameCaps => 'ASTUTE+';

  @override
  String trialDaysFree(int days) {
    return '$days日間無料';
  }

  @override
  String get seeThePlans => 'プランを見る';

  @override
  String get recordStartsToday => 'あなたの記録は今日から始まります。';

  @override
  String dayWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '日',
      one: '日',
    );
    return '$_temp0';
  }

  @override
  String pillReadWord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '枚読了',
      one: '枚読了',
    );
    return '$_temp0';
  }

  @override
  String nPillsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n枚読了',
      one: '1枚読了',
    );
    return '$_temp0';
  }

  @override
  String nWeeksKept(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n週達成',
      one: '1週達成',
    );
    return '$_temp0';
  }

  @override
  String nComingBack(int n) {
    return '$n枚が再登場';
  }

  @override
  String nFreezesInHand(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'フリーズ$n個',
      one: 'フリーズ1個',
    );
    return '$_temp0';
  }

  @override
  String get freePlan => '無料プラン';

  @override
  String get welcomeBack => 'おかえりなさい';

  @override
  String get comebackTitle => 'また会えてうれしいです。';

  @override
  String get comebackStillYours => '今もあなたのもの';

  @override
  String bestStreakStillRecord(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日',
      one: '1日',
    );
    return '$_temp0が今も最高記録です。今日の5枚を読めば、カウンターは1から再開します。';
  }

  @override
  String stillMostKeptTopic(String topic) {
    return '$topicは今も、いちばん保存している分野です';
  }

  @override
  String cardsDueBackToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '正解したカード$n枚が今日戻ってきます',
      one: '正解したカード1枚が今日戻ってきます',
    );
    return '$_temp0';
  }

  @override
  String get startAgainWithTodaysFive => '今日の5枚から再開';

  @override
  String moveMyReminderTo(String time) {
    return '通知を$timeに変更';
  }

  @override
  String dailyNudgeMovedTo(String time) {
    return '毎日の通知を$timeに変更しました。';
  }

  @override
  String get reminderAskTitle => '何時にお知らせしましょうか？';

  @override
  String get reminderAskLine => '通知は1日1回、カードの中から質問を1つお届けします。';

  @override
  String get reminderAskTrialLine => 'トライアルが終わる2日前にお知らせします。';

  @override
  String get reminderAskMorning => '朝';

  @override
  String get reminderAskLunch => 'お昼';

  @override
  String get reminderAskEvening => '夜';

  @override
  String get reminderAskOther => '別の時間';

  @override
  String get reminderAskPick => '自分で選ぶ';

  @override
  String get reminderAskUsual => 'いつも読んでいる時間';

  @override
  String get reminderAskYes => '通知を受け取る';

  @override
  String get reminderAskNotNow => '今はしない';

  @override
  String get placeAskTitle => 'あなたの住む場所のカード';

  @override
  String get placeAskLine => 'ときどき、あなたの住む場所についてのカードを配ります。その歴史や科学、意外な一面まで。';

  @override
  String get placeOnlyCity => '保存するのは都市名だけ。正確な位置は保存しません。';

  @override
  String get placeAskPreviewLine => 'あなたの近く · モデナ';

  @override
  String get placeAskPreviewQuestion => 'ギルランディーナの塔は傾いている。どれくらい？';

  @override
  String get placeAskYes => '位置情報を使う';

  @override
  String get placeAskNotNow => '今はしない';

  @override
  String get placeRowTitle => '住んでいる場所';

  @override
  String get placeRowOff => 'オフ';

  @override
  String get placeRowOffLine => 'オンにすると、住んでいる場所のカードが届きます。';

  @override
  String get placeSwitchOn => 'オンにする';

  @override
  String get placeUseNow => '今の位置情報を使う';

  @override
  String get placeRemove => '削除';

  @override
  String placeSetTo(String place) {
    return '住んでいる場所：$place';
  }

  @override
  String get placeRemoved => '削除しました。Astuteは住んでいる場所をもう保存していません。';

  @override
  String get placeNotFound => '今は現在地がわかりませんでした。別の日にもう一度試します。';

  @override
  String get placeDeniedNote => '大丈夫です。プロフィールからいつでもオンにできます。';

  @override
  String get placeServicesOff => 'この端末の位置情報サービスがオフです。設定でオンにしてから、もう一度お試しください。';

  @override
  String get placeNotHere => 'この端末では現在地がわかりません。';

  @override
  String get notifSettingsTitle => 'Astuteの通知がオフです';

  @override
  String get notifSettingsBody => 'スマートフォンが確認するのは一度だけです。設定で通知を許可すると、毎日5枚が届きます。';

  @override
  String get placeSettingsTitle => 'Astuteの位置情報がオフです';

  @override
  String get placeSettingsBody =>
      '住んでいる場所のカードを受け取るには、設定でAstuteに位置情報の使用を許可してください。保存するのは都市名だけです。';

  @override
  String get placeSettingsOpen => '設定を開く';

  @override
  String trialWarningTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+のトライアルは$days日後に終了します。',
      one: 'Astute+のトライアルは明日で終了します。',
      zero: 'Astute+のトライアルは今日で終了します。',
    );
    return '$_temp0';
  }

  @override
  String trialWarningBody(String date, String price, String path) {
    return '$dateに、$priceの年間プランが始まります。続ける場合は、何もしなくて大丈夫です。解約するには：$path';
  }

  @override
  String trialEndsNotice(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'トライアルは$days日後に終了',
      one: 'トライアルは明日で終了',
      zero: 'トライアルは今日で終了',
    );
    return '$_temp0';
  }

  @override
  String get trialNoticeManage => '管理';

  @override
  String subjectsInTheMix(int n, int total) {
    return '$total分野中$n分野がミックスに';
  }

  @override
  String get mixLeaveOut => '外す';

  @override
  String get mixPutBack => '戻す';

  @override
  String get lovesTitle => '好きな3つを選んで';

  @override
  String get lovesLine => 'プロフィールでいつでも変えられます。';

  @override
  String lovesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n / 3',
      zero: '3つまでタップ',
    );
    return '$_temp0';
  }

  @override
  String get skipsTitle => '避けたいテーマは？';

  @override
  String skipsFull(int n) {
    return '最大$n個。タップで元に戻せます。';
  }

  @override
  String get lovesFull => '3つまでです。どれかをタップして外してください。';

  @override
  String get lovesProfileTitle => '好きな分野';

  @override
  String get lovesProfileNone => 'まだありません。3つまで選ぶと、よく出てくるようになります。';

  @override
  String get lovesEditLine => '3つまで。毎日の5枚によく出てきます。';

  @override
  String get next => '次へ';

  @override
  String get whatShouldWeTalkAbout => '何について話しますか？';

  @override
  String get fivePillsADayPick =>
      '1日5枚のカードを、毎朝新しく。ミックスに入れる分野を選んでください — あとで変えられます。';

  @override
  String startWithNTopics(int n) {
    return '$n分野で始める';
  }

  @override
  String saveNTopics(int n) {
    return '$n分野を保存';
  }

  @override
  String pickAtLeastN(int n) {
    return '$nつ以上選んでください';
  }

  @override
  String get swipeToSeeMore => 'スワイプして続きを見る';

  @override
  String get introFiveTitle => '1日5枚のカード';

  @override
  String get introFiveLine => '答えて、自信の度合いを選んで、当たっていたか確かめる。';

  @override
  String get introSureTitle => '自信の度合いを答える';

  @override
  String get introSureLine => 'その自信で答えたとき、どれくらい当たっているかをAstuteが示します。';

  @override
  String get introSourceTitle => 'どのカードも出典つき';

  @override
  String get introSourceLine => 'カードはAIで書いています。確認の方法はこちら。';

  @override
  String get tagline => '物事の「なぜ」を学び、自分の知識をどこまで信じていいかを知る';

  @override
  String get continueWithApple => 'Appleで続ける';

  @override
  String get continueWithGoogle => 'Googleで続ける';

  @override
  String get startReading => 'はじめる';

  @override
  String get haveAnAccount => 'アカウントをお持ちですか？';

  @override
  String get signInLink => 'サインイン';

  @override
  String get signInWelcomeTitle => 'おかえりなさい';

  @override
  String get signInWelcomeLine => 'サインインすると、連続記録も保存したカードも記録も戻ってきます。';

  @override
  String get keepStreakOnNewPhone => '新しいスマホでも連続記録を続ける';

  @override
  String get keepStreakTitle => '連続記録を守る';

  @override
  String get keepStreakLine =>
      'サインインすれば、新しいスマホでもここから続けられます。連続記録も、保存したカードも、記録も。';

  @override
  String get signInNotNow => '今はしない';

  @override
  String subjectName(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'thinking': '思考',
      'science': '科学',
      'maths': '数学',
      'space': '宇宙',
      'psychology': '心理学',
      'economics': '経済',
      'technology': 'テクノロジー',
      'history': '歴史',
      'human_body': '人体',
      'philosophy': '哲学',
      'pop_culture': 'ポップカルチャー',
      'nature': '自然',
      'language': '言語',
      'weird_facts': 'へんな事実',
      'sport': 'スポーツ',
      'cinema': '映画',
      'music': '音楽',
      'art': 'アート',
      'medicine': '医学',
      'food': '食',
      'life': '暮らし',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get cardsInEnglishNote => 'カードは今のところ英語です。アプリはあなたの言語で表示されます。';

  @override
  String termsLine(String terms, String privacy) {
    return '続けると$termsと$privacyに同意したことになります';
  }

  @override
  String get termsLineTerms => '利用規約';

  @override
  String get termsLinePrivacy => 'プライバシーポリシー';

  @override
  String get skip => 'スキップ';

  @override
  String get barMoveCaps => '持ち帰ること';

  @override
  String get widgetFootPlain => '5枚のカード、2分。';

  @override
  String widgetFootStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日連続',
      one: '1日連続',
    );
    return '$_temp0';
  }

  @override
  String get widgetFootDone => '今日は完了';

  @override
  String get widgetStreakStart => '今日の5枚を読んで連続記録を始めよう。';

  @override
  String get widgetFiveTitle => '今日の5枚';

  @override
  String widgetFiveRead(int n) {
    return '5枚中$n枚読了';
  }

  @override
  String get widgetFiveDone => '5枚すべて読了';

  @override
  String get widgetFiveWaiting => '新しい5枚が待っています';

  @override
  String get widgetShelfTitle => '探す';

  @override
  String get widgetShelfFrom => '「探す」から';

  @override
  String get dayStreakCaps => '日連続';

  @override
  String sourceLabel(String source) {
    return '出典 · $source';
  }

  @override
  String sourceLabelKind(String kind, String source) {
    return '$kind・$source';
  }

  @override
  String deeperFootLabel(String source) {
    return 'もっと深く。出典：$source';
  }

  @override
  String get sourceKindPaper => '研究';

  @override
  String get sourceKindBook => '書籍';

  @override
  String get sourceKindInstitution => '機関';

  @override
  String get sourceKindDocument => '原資料';

  @override
  String get sourceKindData => 'データ';

  @override
  String get sourceKindReference => '参考図書';

  @override
  String get sourceKindNews => '新聞';

  @override
  String get sourceKindCompany => '企業資料';

  @override
  String get sourceKindStandard => '規格';

  @override
  String get sourceKindArithmetic => '計算';

  @override
  String get plusIsActive => 'ASTUTE+ 有効';

  @override
  String tryFreeThen(int days, String price, String suffix) {
    return '$days日間無料で試す。その後$price$suffix';
  }

  @override
  String subscribeFor(String price, String suffix) {
    return '$price$suffixで登録';
  }

  @override
  String get paywallRecordTitle => '本当の実力を、知ろう。';

  @override
  String get paywallRecordMark => '本当の';

  @override
  String get paywallRecordLine => '自信と正解率を、週ごとに。';

  @override
  String paywallRecordOver(int sure, int right) {
    return '自信は$sure%、正解は$right%。差が縮まっているか、Astute+で見えます。';
  }

  @override
  String paywallRecordUnder(int sure, int right) {
    return '自信は$sure%、正解は$right%。思っているより、よく知っています。';
  }

  @override
  String paywallRecordEven(int sure, int right) {
    return '自信は$sure%、正解は$right%。ほぼぴったり。続くかどうか、Astute+で見えます。';
  }

  @override
  String get paywallOutcomeTitle => '誰にもだまされない人に。';

  @override
  String get paywallOutcomeMark => 'だまされない';

  @override
  String get paywallOutcomeLine => 'あなたのための5枚。間違えたカードはまた出てきます。';

  @override
  String get paywallFiveTitle => '5枚すべて、あなたのもの。';

  @override
  String get paywallFiveMark => 'あなたのもの。';

  @override
  String get paywallReadTitle => '読んだものを、日ごとに。';

  @override
  String get paywallReadMark => '日ごとに。';

  @override
  String get paywallReadLine => '無料版では直近7日分。Astute+ならすべて。';

  @override
  String get perkGapTitle => 'ずれを、週ごとに';

  @override
  String get perkGapLine => 'あなたの旅を週ごとに：自信の高さと正解率、そして何度も見逃している手。';

  @override
  String get perkOwnFiveTitle => '5枚すべて、あなたのために';

  @override
  String get perkOwnFiveLine => '毎日、あなたのレベルで。間違えたカードは戻ってきます。';

  @override
  String get perkReadTitle => '読んだすべての日';

  @override
  String get perkReadLine => '最近の日々を、それぞれ5枚のカードとともに、もう一度開けます。';

  @override
  String get perkAskTitle => 'どのカードも、AIが日本語で解説';

  @override
  String get perkAskLine => 'そのあと、新しい問題で腕試し。';

  @override
  String get perkCoachTitle => '毎週、あなたについてのメモ';

  @override
  String get perkCoachLine => '頼めばAIが書きます。つまずく所と、練習すること。';

  @override
  String get threeTitle => '今日の3問';

  @override
  String threeStep(int n, int total) {
    return '$n / $total';
  }

  @override
  String get threeSame => '今日はみんな同じ3問。約1分。';

  @override
  String threeYouSaid(String guess) {
    return 'あなたの答え: $guess';
  }

  @override
  String threePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '+$n点',
      zero: '得点なし',
    );
    return '$_temp0';
  }

  @override
  String get threeNext => '次へ';

  @override
  String get threeSeeScore => 'スコアを見る';

  @override
  String get threeDone => '今日の3問 · 完了';

  @override
  String get threeYou => 'あなた';

  @override
  String whyMissing(String move) {
    return '見落としがちな考え方：$move';
  }

  @override
  String whyMoveAgain(String move) {
    return '$move、新しい場面でもう一度';
  }

  @override
  String get whyAgain => 'もう一度見直すために';

  @override
  String whyGoal(String goal) {
    return 'あなたの目標のために：$goal';
  }

  @override
  String whyLiked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '気に入ったカード$n枚と似ています',
    );
    return '$_temp0';
  }

  @override
  String whyHard(String subject) {
    return '難しめ：$subjectが得意なあなたに';
  }

  @override
  String whyLevel(String subject) {
    return '$subjectのあなたのレベルに合わせて';
  }

  @override
  String whyGentle(String subject) {
    return '$subjectへのやさしい入り口';
  }

  @override
  String whyYourSubject(String subject) {
    return 'あなたの分野、$subjectから';
  }

  @override
  String get whyRandom => 'あなたの分野からランダムに';

  @override
  String get whyTitle => 'このカードの理由';

  @override
  String whyTrains(String move) {
    return '鍛える考え方：$move';
  }

  @override
  String whyMet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'これまで$n回出会いました。',
    );
    return '$_temp0';
  }

  @override
  String whyRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '正解$n回。',
      zero: 'まだ正解なし。',
    );
    return '$_temp0';
  }

  @override
  String whyLevelRow(String subject) {
    return '$subjectでのレベル';
  }

  @override
  String whyLevelWord(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'starting': 'はじめたばかり',
      'some': '上達中',
      'strong': '得意',
      'other': '上達中',
    });
    return '$_temp0';
  }

  @override
  String get whyLastMetRow => 'この考え方に最後に出会ったのは';

  @override
  String whyDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日前',
      one: '昨日',
      zero: '今日',
    );
    return '$_temp0';
  }

  @override
  String get whyGoalRow => 'あなたの目標';

  @override
  String get whyLikedRow => '気に入った似たカード';

  @override
  String get whyRandomLine => '無料プランでは、毎日の一部を選んだ分野からランダムに配ります。';

  @override
  String get whyPlusLine =>
      'Astute+なら5枚すべてがあなたのために選ばれます。レベルに合わせ、好みに寄せ、見落としがちな考え方がまた出てきます。';

  @override
  String get whyMakeMine => '5枚すべてを自分用に';

  @override
  String get whyMore => 'これに似たものを増やす';

  @override
  String get whyMoreDone => '似たものを増やします';

  @override
  String get whyLess => '減らす';

  @override
  String get whyTune => '配分を調整する';

  @override
  String get searchTry => '試してみる';

  @override
  String get searchByNeed => '目的から';

  @override
  String get searchByKind => '種類から';

  @override
  String kindName(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'play': '遊べる',
      'quiz': 'クイズ',
      'estimate': '見積もり',
      'debate': 'ディベート',
      'quick': 'すぐ読める',
      'other': 'カード',
    });
    return '$_temp0';
  }

  @override
  String kindCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n枚');
    return '$_temp0';
  }

  @override
  String get areaUsefulFor => '役立つ場面';

  @override
  String areaPaths(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nつのコース・各10枚',
    );
    return '$_temp0';
  }

  @override
  String get areaMoves => 'ここで鍛える考え方';

  @override
  String get areaMoreCards => 'ほかのカード';

  @override
  String get pathKicker => 'コース';

  @override
  String pathMeta(String subject, int n, int minutes) {
    return '$subject・$n枚・約$minutes分';
  }

  @override
  String pathPartOf(int part, int parts) {
    return 'レベル$part／$parts';
  }

  @override
  String pathTrains(String moves) {
    return '鍛える考え方：$moves';
  }

  @override
  String pathReadOf(int n, int total) {
    return '$total枚中$n枚読了';
  }

  @override
  String get pathFreeTag => '無料';

  @override
  String get pathStart => 'コースを始める';

  @override
  String pathContinueAt(int n) {
    return '続ける・$n枚目';
  }

  @override
  String get pathContinue => '続ける';

  @override
  String get notesTitle => 'メモ';

  @override
  String get noteYours => 'あなたのメモ';

  @override
  String get noteAdd => 'メモを追加';

  @override
  String get noteEdit => '編集';

  @override
  String get noteSave => '保存';

  @override
  String get noteDelete => 'メモを削除';

  @override
  String get noteHint => 'このカードで覚えておきたいことは？';

  @override
  String get notesEmpty => 'まだメモはありません。保存したカードを開いて、覚えておきたいことを書きましょう。';

  @override
  String get pathUnlock => 'すべてのコースを解放';

  @override
  String get pathFreeLine => 'どのコースも最初の2枚は無料です。';

  @override
  String pathNextPart(int n) {
    return 'レベル$n：さらに深く';
  }

  @override
  String pathDeeperLine(int n) {
    return '同じテーマでさらに$n枚、より難しく。';
  }

  @override
  String get pathAgain => 'もう一度読む';

  @override
  String get subjectKicker => '分野';

  @override
  String subjectReadOf(int n, int total) {
    return '$total枚中$n枚読了';
  }

  @override
  String subjectRight(int right, int answered) {
    return '$answered問中$right問正解';
  }

  @override
  String subjectToNext(int n, int level) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'レベル$levelまであと$n問正解',
    );
    return '$_temp0';
  }

  @override
  String get subjectLevel => 'レベル';

  @override
  String subjectInside(String subject) {
    return '$subjectの中身';
  }

  @override
  String get journeySubjectsTap => '分野をタップすると、その分野のページが開きます。';

  @override
  String moveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': '基準率',
      'survivorship': '生存者バイアス',
      'regression': '平均への回帰',
      'confirmation': '確証バイアス',
      'anchoring': 'アンカリング',
      'sampling': 'サンプリング',
      'confounding': '交絡',
      'counterfactual': '何と比べて',
      'multipleComparisons': '多重比較',
      'availability': '利用可能性',
      'sunkCost': 'サンクコスト',
      'conjunction': '連言錯誤',
      'conditional': '条件付き確率',
      'independence': '独立性',
      'coincidence': '偶然の一致',
      'exponential': '指数関数的成長',
      'reflection': 'すぐ浮かぶ答え',
      'simpson': '集計の罠',
      'estimation': '見積もり',
      'computation': '計算してみる',
      'other': '考え方',
    });
    return '$_temp0';
  }

  @override
  String moveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': '検査の精度は、あなたが当てはまる確率ではない',
      'survivorship': '手元のデータは生き残ったデータだ',
      'regression': '極端な値は自然と平均に戻る',
      'confirmation': '「はい」を探すのは検証ではない',
      'anchoring': '最初に出た数字がその後の数字をすべて動かす',
      'sampling': '誰がサンプルに入るかで、言えることが決まる',
      'confounding': '別の何かが両方の原因かもしれない',
      'counterfactual': '比較がなければ変化は何も語らない',
      'multipleComparisons': '十分たくさん試せば一つは通る',
      'availability': '思い浮かべやすいことは、よくあることとは限らない',
      'sunkCost': '使ったものは戻らない。決められるのは残りだけ',
      'conjunction': '細部は話をもっともらしくし、確率を下げる',
      'conditional': '知らされたことが確率を変える',
      'independence': '偶然には記憶がない',
      'coincidence': '試行が多ければ、まれなことも起こる',
      'exponential': '倍々の増え方を直感できる人はいない',
      'reflection': '最初に浮かんだ答えこそ確かめるべき答え',
      'simpson': '全体は、どの部分とも違う向きに傾くことがある',
      'estimation': '答えられない問いを、見積もれる部分に分ける',
      'computation': '最後まで解ける問題',
      'other': '考え方',
    });
    return '$_temp0';
  }

  @override
  String get threeSend => '送る';

  @override
  String get threeWhy => '理由を見る';

  @override
  String threeYesterday(int score) {
    return '昨日の3問: $score / 300';
  }

  @override
  String get fiveTitle => '今日のチャレンジ';

  @override
  String get fiveSame => '今日はみんな同じ5問。約2分。';

  @override
  String get fiveDone => '今日のチャレンジ · 完了';

  @override
  String dailyOf(int max) {
    return '/ $max';
  }

  @override
  String dailyPickRight(String answer) {
    return '正解：$answer';
  }

  @override
  String dailyPickWrong(String answer) {
    return '惜しい。正解：$answer';
  }

  @override
  String dailyYourPick(String answer) {
    return 'あなたの答え：$answer';
  }

  @override
  String dailyBetter(int pct, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日の$n人のうち$pct%を上回りました。',
    );
    return '$_temp0';
  }

  @override
  String dailyPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日はここまでに$n人が挑戦しました。',
    );
    return '$_temp0';
  }

  @override
  String dailyFirst(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日の最初の$n人のひとり。比べるにはまだ人数が足りません。',
      one: '今日いちばん乗り。比べるにはまだ人数が足りません。',
    );
    return '$_temp0';
  }

  @override
  String get dailyCounting => '今日の挑戦者を集計しています…';

  @override
  String dailyAverage(int right, int total, String avg) {
    return '$total問中$right問正解。この問題での読者の平均は$avg問です。';
  }

  @override
  String get dailyUncounted => '今は今日の挑戦者を集計できません。';

  @override
  String get dailyEach => '1問ずつ';

  @override
  String dailyItemRight(int pct) {
    return '今日の挑戦者の$pct%が正解';
  }

  @override
  String dailyItemGuess(String guess) {
    return '今日の平均予想：$guess';
  }

  @override
  String get dailyItemFew => '比べるにはまだ回答が少なすぎます';

  @override
  String fiveYesterday(int score) {
    return '昨日の5問: $score / 500';
  }

  @override
  String fiveShareHead(String date) {
    return 'Astute · 今日のチャレンジ · $date';
  }

  @override
  String fiveChallengeLine(int right) {
    return 'Astuteの今日の5問で$right問正解。私に勝てる？';
  }

  @override
  String get fiveChallengeAll => 'Astuteの今日の5問で全問正解。あなたもできる？';

  @override
  String get fiveChallengeInvite => 'Astuteの今日のチャレンジ。何問正解できる？';

  @override
  String threeShareHeadIn(String subject, String date) {
    return 'Astute · 今日の3問 · $subject · $date';
  }

  @override
  String dailyShareScore(int score, int max, int day) {
    return '$score / $max · $day日目';
  }

  @override
  String dailyShareScoreAlone(int score, int max) {
    return '$score / $max';
  }

  @override
  String get skillsTitle => '学びたいこと';

  @override
  String get skillsTitleMark => '学び';

  @override
  String get skillsLine => '回答するたびにスコアが動きます。選んだものを鍛えるカードには、その印がつきます。';

  @override
  String get skillsDone => '完了';

  @override
  String get skillsFocus => 'フォーカス中';

  @override
  String get skillMarkKicker => 'このカードで鍛えるもの';

  @override
  String skillMarkLabel(String skill) {
    return '$skillを鍛える';
  }

  @override
  String get skillMarkBody => '重点を置いたスキルのひとつです。このようなカードに答えるたびに、そのスコアが動きます。';

  @override
  String get skillMarkOpen => 'このスキルを見る';

  @override
  String get trainingTitle => 'あなたのトレーニング';

  @override
  String get trainingLine => '回答するたびにスコアが動きます。難しいカードに正解すると一番大きく上がります。上限はありません。';

  @override
  String get trainingOthers => 'そのほか';

  @override
  String get trainingEmpty =>
      '上達したいものを選んでください。それを鍛えるカードに答えるたびにスコアが動き、そのカードには印がつきます。';

  @override
  String get trainingPick => 'スキルを選ぶ';

  @override
  String trainingMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ほか$nつ',
      one: 'ほか1つ',
    );
    return '$_temp0';
  }

  @override
  String get aimTitle => 'どこでもっと見抜けるようになりたい？';

  @override
  String get aimLine => 'ひとつ選んでください。毎日そのためのカードがあり、いつでも変えられます。';

  @override
  String aimWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今週このためのカード $n 枚',
      zero: '今週はこのためのカードなし',
    );
    return '$_temp0';
  }

  @override
  String answersRightOf(int right, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      right,
      locale: localeName,
      other: '$n 問中 $right 問正解',
    );
    return '$_temp0';
  }

  @override
  String get aimOpen => 'この目標のためのすべて';

  @override
  String get aimPlus => 'Astute+ なら：このテーマのコースすべてと、つまずきを知らせる毎週のメモ。';

  @override
  String get aimNone => 'どこでもっと見抜けるようになりたいか選ぶと、毎日そのためのカードが届きます。';

  @override
  String get aimPick => '目標を選ぶ';

  @override
  String get strengthsTitle => 'あなたの得意分野';

  @override
  String get strengthsLine => '選んだものではなく、あなたの答えから：どこでよく正解し、どこでつまずくか。';

  @override
  String strengthsFew(String skills) {
    return 'まだ答えが少ないもの：$skills';
  }

  @override
  String strengthsPractice(String skill) {
    return '$skillを練習する';
  }

  @override
  String get strengthsBest => 'あなたの強み';

  @override
  String get strengthsWeak => 'いちばんつまずくところ';

  @override
  String get strengthsLocked => 'いちばんつまずくところと、残りのすべては Astute+ で。';

  @override
  String get strengthsEmpty => 'あと少し答えると、ここに得意分野が表示されます。';

  @override
  String get readTitle => 'もう見抜けているところ';

  @override
  String get readBlind => 'あなたの盲点';

  @override
  String get readLocked => '盲点を鍛える5枚のカードと、プロフィールのすべては Astute+ で。';

  @override
  String get readEmpty => 'あと少し答えると、見抜けているところとそうでないところがここに表示されます。';

  @override
  String get readNoAim =>
      '上で、どこでもっと見抜けるようになりたいかを選んでください。答えから、もう見抜けているところがわかります。';

  @override
  String get readLine => 'この目標に必要なスキルを、あなたの答えから読み取りました。見抜けているところと、盲点。';

  @override
  String get readOthers => 'プロフィールのほかの部分';

  @override
  String get focusTitle => '今週のフォーカス';

  @override
  String get focusFromGoal => 'あなたの目標から選びました。毎週ちがうスキルです。';

  @override
  String get focusFromMisses => 'あなたの答えから選びました。いちばんつまずくところです。';

  @override
  String get focusLine => 'これを鍛えるカードには印がつきます。日曜日に、今週の結果がわかります。';

  @override
  String focusLast(String skill) {
    return '先週：$skill';
  }

  @override
  String focusNext(String skill) {
    return '月曜日から：$skill';
  }

  @override
  String get focusResult => '今週の結果';

  @override
  String get focusPlus => 'Astute+ なら、あなたの答えがフォーカスを選びます。いちばんつまずくところです。';

  @override
  String get focusMarkBody => '今週はこのスキルを鍛えます。これを鍛えるカードにはこの印がつきます。日曜日に結果がわかります。';

  @override
  String focusShelf(String skill) {
    return '今週のフォーカス：$skill';
  }

  @override
  String get focusShelfLine => 'これを鍛える、まだ読んでいないカード。';

  @override
  String get focusOpen => 'あなたの一週間';

  @override
  String get scoreTitle => 'Astuteスコア';

  @override
  String scoreWeek(String n) {
    return '今週 $n';
  }

  @override
  String get scoreStart => '最初の回答から始まります。';

  @override
  String scoreMoveLabel(String name, String n) {
    return '$name：この回答で $n';
  }

  @override
  String scoreAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n回の回答から',
      one: '1回の回答から',
    );
    return '$_temp0';
  }

  @override
  String get videoKicker => '動画';

  @override
  String get videoPlay => '再生';

  @override
  String get videoPause => '一時停止';

  @override
  String get videoWatchAgain => 'もう一度見る';

  @override
  String get videoOffline => '動画には接続が必要です。タップしてもう一度試してください。';

  @override
  String get skillsRowTitle => '学びたいこと';

  @override
  String skillName(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': '批判的思考',
      'decisions': 'より良い決断',
      'money': 'お金と貯蓄',
      'numbers': '数字と統計',
      'talk': '伝える力',
      'persuade': '説得する力',
      'people': '人を理解する',
      'fakes': 'フェイクを見抜く',
      'science': '科学者のように考える',
      'focus': '集中力',
      'lead': 'リーダーシップ',
      'culture': '一般教養',
      'other': '$key',
    });
    return '$_temp0';
  }

  @override
  String skillLine(String key) {
    String _temp0 = intl.Intl.selectLogic(key, {
      'critical': 'まっとうな論証と、だます論証を見分ける。',
      'decisions': '勘ではなく、リスクと確率で選ぶ。',
      'money': '価格、利息、セール。お金の行き先を知る。',
      'numbers': '割合やグラフにだまされずに読む。',
      'talk': '話しても書いても、伝わるようにする。',
      'persuade': '説得する力と、説得されていると気づく力。',
      'people': '人がなぜそうするのかを知る。',
      'fakes': '偽ニュース、加工写真、誇張された研究を見抜く。',
      'science': '信じる前に、考えを試す。',
      'focus': '大事なところに、より長く注意を向ける。',
      'lead': 'チームを導き、みんなのために決める。',
      'culture': '歴史、科学、芸術。誰もが引用すること。',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get perkFiveShort => 'あなたのレベルで。間違えたカードはまた出てきます。';

  @override
  String get perkShelvesTitle => '15分で読める本と、すべてのコース';

  @override
  String get perkShelvesLine => 'すべて開放。本は音声でも。';

  @override
  String get perkGapShort => '自信と正解率をくらべます。';

  @override
  String get perkReadShort => 'いつでも開き直せます。';

  @override
  String get trialToday => '今日 · Astute+のすべてを無料で';

  @override
  String trialReminder(int day) {
    return '$day日目 · お知らせします';
  }

  @override
  String trialCharge(int day, String price, String plan) {
    String _temp0 = intl.Intl.selectLogic(plan, {'year': '年額', 'other': '月額'});
    return '$day日目 · $_temp0$price、キャンセルするまで自動更新';
  }

  @override
  String chargedTodayRenews(String price, String suffix) {
    return '本日$price$suffixを請求し、キャンセルするまで自動更新されます';
  }

  @override
  String renewsAfterFree(int days, String price, String suffix) {
    return '$days日間無料、その後$price$suffix。キャンセルするまで自動更新されます';
  }

  @override
  String cancelHow(String where) {
    return '$whereからいつでもキャンセルできます（更新の24時間前まで）。';
  }

  @override
  String get cancelWhereIos => '設定 › あなたの名前 › サブスクリプション';

  @override
  String get cancelWhereAndroid => 'Google Play › お支払いと定期購入 › 定期購入';

  @override
  String storeAsking(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'App Storeに価格を問い合わせています…',
      'other': 'Google Playに価格を問い合わせています…',
    });
    return '$_temp0';
  }

  @override
  String storeUnreachable(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'App Storeに接続できませんでした',
      'other': 'Google Playに接続できませんでした',
    });
    return '$_temp0';
  }

  @override
  String get storeUnreachableLine => '価格と無料体験はストアから届きます。接続を確認して、もう一度お試しください。';

  @override
  String get tryAgain => 'もう一度試す';

  @override
  String get purchasePending => '承認待ちです。支払いが完了すると Astute+ が使えるようになります。';

  @override
  String get oneMoment => '少々お待ちください…';

  @override
  String get purchaseConfirming => 'お支払いを確認しています…';

  @override
  String get purchaseConfirmingSlow =>
      'いつもより時間がかかっています。お支払いは安全です。Astute+ は自動で使えるようになります。';

  @override
  String get closeLabel => '閉じる';

  @override
  String get thatDidNotGoThrough => '処理できませんでした。';

  @override
  String get plusIsBack => 'Astute+が戻りました。';

  @override
  String get nothingToRestore => 'このアカウントに復元するものはありません。';

  @override
  String get planYearly => '年額';

  @override
  String get planMonthly => '月額';

  @override
  String get perYearShort => '/年';

  @override
  String get perMonthShort => '/月';

  @override
  String get perYear => '/年';

  @override
  String aMonth(String price) {
    return '月あたり$price';
  }

  @override
  String savePercent(int n) {
    return '$n%お得';
  }

  @override
  String get perMonth => '/月';

  @override
  String get billedMonthly => '毎月請求';

  @override
  String get cancelTheTrial => 'トライアルをキャンセル';

  @override
  String get cancelAnyTime => 'いつでもキャンセル可能';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get termsOfUse => '利用規約';

  @override
  String get privacyPolicy => 'プライバシー';

  @override
  String planPrice(String label, String price, String per) {
    return '$label、$price $per';
  }

  @override
  String get pickASideNoRightAnswer => 'どちらかを選んでください。正解はありません。';

  @override
  String get estimateCloseEnough => '見積もってください。近ければ正解です。';

  @override
  String get tapToReveal => 'タップで表示';

  @override
  String get verdictRight => '正解。';

  @override
  String get verdictClose => '十分近い。';

  @override
  String get verdictWrong => '惜しい。';

  @override
  String verdictSure(int pct) {
    return '自信は$pct%でした。';
  }

  @override
  String verdictYouSaid(String given) {
    return 'あなたの答え：$given';
  }

  @override
  String verdictYouSaidSure(String given, int pct) {
    return 'あなたの答え：$given（自信$pct%）';
  }

  @override
  String verdictRightIs(String answer) {
    return '正解：$answer';
  }

  @override
  String verdictRightWithin(String answer, String low, String high) {
    return '正解：$answer（$low〜$highなら正解）';
  }

  @override
  String get giveMeANudge => 'ヒントをください';

  @override
  String get beingRightMattersLess => '正解することより、どれくらい正解するかを知ることのほうが大事です。';

  @override
  String get writeItBeforeTheirs => '相手の答えを読む前に書いてください。';

  @override
  String get youAnsweredThisOne => 'これは回答済みです。';

  @override
  String get reviewGotIt => '正解';

  @override
  String get reviewNotThisTime => '今回は不正解';

  @override
  String get reviewSkipped => 'これはスキップしました';

  @override
  String get reviewYourSide => 'あなたの立場';

  @override
  String get reviewYourAnswer => 'あなたの答え';

  @override
  String get reviewTapForWhy => '答えをタップすると理由が見られます。';

  @override
  String reviewYouSaid(String answer) {
    return 'あなたの答え：$answer';
  }

  @override
  String difficultyLabel(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'easy': 'やさしい',
      'medium': 'ふつう',
      'hard': 'むずかしい',
      'other': '$id',
    });
    return '$_temp0';
  }

  @override
  String commitBeforeYouTurn(String difficulty) {
    return '$difficulty · めくる前に答えを決めてください。';
  }

  @override
  String get yourAnswer => 'あなたの答え';

  @override
  String get checkMyAnswer => '答え合わせ';

  @override
  String get howSureAreYou => 'どのくらい自信がありますか？';

  @override
  String percentSure(int n) {
    return '自信$n%';
  }

  @override
  String get inOneLineWhy => 'ひと言で — なぜ？';

  @override
  String get because => 'なぜなら…';

  @override
  String get nowShowMeTheOtherSide => '反対側を見る';

  @override
  String get skipShowMeAnyway => 'スキップ — そのまま見る';

  @override
  String get youTookCaps => 'あなたの選択';

  @override
  String get putSimplyCaps => 'かんたんに言うと';

  @override
  String get explainLikeImThree => '子どもにもわかるように';

  @override
  String get whatTheOtherSideSaysCaps => '反対側の言い分';

  @override
  String get whatTheOtherSideSays => '反対側の言い分';

  @override
  String theTrap(String trap) {
    return '落とし穴：$trap';
  }

  @override
  String youTookTheSide(String side) {
    return '選んだ側：$side';
  }

  @override
  String atPercentSure(int n) {
    return '（自信$n%）';
  }

  @override
  String youGotThisOne(String sure) {
    return 'これは正解$sure';
  }

  @override
  String youSaidAnswer(String answer, String sure) {
    return 'あなたの答え：$answer$sure';
  }

  @override
  String get swipeForTheNextOne => 'スワイプで次へ';

  @override
  String get musicSound => '音楽カードの音';

  @override
  String get musicSoundIsOff => '音楽カードの音はオフです。';

  @override
  String get musicSoundTurnOn => 'オンにする';

  @override
  String get thatWasTheOnlyOne => 'これが最後の1枚でした';

  @override
  String get lastOne => '最後の1枚';

  @override
  String deckEndTitle(String word) {
    return '$word枚、これで全部です。';
  }

  @override
  String get deckEndAgain => '最初からもう一度';

  @override
  String indexOfN(int i, int n) {
    return '$i/$n';
  }

  @override
  String get couldNotRenderCard => 'カードを描画できませんでした。';

  @override
  String get textCopiedInstead => '代わりにテキストをコピーしました。';

  @override
  String get copiedToClipboard => 'クリップボードにコピーしました。';

  @override
  String get rendering => '描画中…';

  @override
  String get theSourceGoesWithIt => '出典も一緒に';

  @override
  String get shareMyDay => 'シェア';

  @override
  String climbedTo(String rung) {
    return '今日で$rungに上がりました';
  }

  @override
  String rightOfAsked(int right, int asked) {
    return '$asked問中$right問正解';
  }

  @override
  String saidSure(int sure) {
    return '確信度$sure%';
  }

  @override
  String cardsCameBack(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '数日前に答えた$n枚のカード。まだ覚えているか確かめよう',
    );
    return '$_temp0';
  }

  @override
  String get cameBack => 'まだ覚えてる？';

  @override
  String get holdACardYouLike => '気に入ったら長押し';

  @override
  String likedToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日$n枚にいいね',
    );
    return '$_temp0';
  }

  @override
  String get liked => 'いいね';

  @override
  String likedN(int n) {
    return 'いいね · $n';
  }

  @override
  String get nothingLikedYet => 'まだいいねはありません';

  @override
  String get likeThisPill => 'このカードにいいね';

  @override
  String get removeFromLiked => 'いいねを外す';

  @override
  String get removedFromLiked => 'いいねを外しました。';

  @override
  String get lessLikeThis => 'こういうのは少なめに';

  @override
  String get whatYouLikedLandsHere => 'もう一度読みたいカード';

  @override
  String get holdToLikeLandsHere => '気に入ったカードを長押しするとここに集まり、同じようなカードが増えます。';

  @override
  String get tapTheBookmarkLandsHere =>
      'カードのブックマークを押すとここに集まります — 考え方を変えたカードを、手元に。';

  @override
  String get nudgeTitle => '今日の5枚が届いています';

  @override
  String get nudgeEveningTitle => '今日の5枚、まだ間に合います';

  @override
  String get nudgeBookTitle => '今週は無料';

  @override
  String nudgeBookBody(String title, String author, int minutes) {
    return '$author『$title』の大事なアイデアを$minutes分で。';
  }

  @override
  String get nudgeFreezeTitle => 'フリーズが効いています';

  @override
  String nudgeFreezeBody(String question) {
    return '昨日はカバーされました。今日：$question';
  }

  @override
  String get nudgeSureTitle => 'これには自信がありましたね';

  @override
  String nudgeSureBody(String question, int sure) {
    return '$question — $sure%と答えました。';
  }

  @override
  String nudgeTwoWeeksTitle(int read) {
    return '2週間前、$read枚読んでいました';
  }

  @override
  String nudgeTwoWeeksBody(int gap, String question) {
    return '自信は$gapポイントずれていました。今日：$question';
  }

  @override
  String nudgeTwoWeeksBodyNoGap(int answered, String question) {
    return 'これまで$answered問回答。今日：$question';
  }

  @override
  String get yourJourney => 'あなたの旅';

  @override
  String journeySince(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '前回（$days日前）から',
      one: '前回（昨日）から',
      zero: '前回（今日）から',
    );
    return '$_temp0';
  }

  @override
  String journeySinceMark(String n) {
    return '前回から$n';
  }

  @override
  String get thePath => '道のり';

  @override
  String get youAreHere => '現在地';

  @override
  String reachedOn(String date) {
    return '$dateに到達';
  }

  @override
  String readSoFar(int n, int of) {
    return 'これまで$of枚中$n枚';
  }

  @override
  String nRead(int n) {
    return '$n枚';
  }

  @override
  String get topLevel => '最上位';

  @override
  String plusNToday(int n) {
    return '今日 +$n';
  }

  @override
  String get bySubject => '分野別';

  @override
  String get pts => 'ポイント';

  @override
  String nStillWithYou(int n) {
    return '$n枚がまだ記憶に';
  }

  @override
  String nMoves(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '型$n個');
    return '$_temp0';
  }

  @override
  String get scoreStartsToday => 'スコアは今日の5枚から始まります。';

  @override
  String get anonymousUsage => '利用データ';

  @override
  String get anonymousUsageLine =>
      'アプリの使われ方（読まれた・保存された・話されたカード、うまくいかなかったこと）を送ります。次のカードをよくするためです。名前もメールも、書いた内容も送りません。';

  @override
  String get usageOn => '共有中。名前も、書いた言葉も含みません。';

  @override
  String get usageOff => 'もう何も計測しません。';

  @override
  String get consentTitle => 'Astute の改善に協力しませんか？';

  @override
  String get consentLine => 'アプリの使い方を共有します。名前、メール、書いた内容は送りません。';

  @override
  String get consentCardLine => 'アプリの使われ方を数えます。広告はなく、名前も使いません。';

  @override
  String get consentNo => 'いいえ、結構です';

  @override
  String get consentYes => 'はい、共有します';

  @override
  String consentChangeLater(String profile, String setting) {
    return '$profileの「$setting」からいつでも変更できます。';
  }

  @override
  String get genresTitle => 'どの部分を？';

  @override
  String get genresLine => 'ジャンルをタップすると外せます。長押しすると、中の小さなテーマがすぐ下に開きます。';

  @override
  String get partsOfferLine => '数日読んで、カードのことがわかってきたはず。分野ごとに、読みたい部分だけを残せます。';

  @override
  String get partsOfferRow => '各分野の好きな部分を選ぶ';

  @override
  String get partsOfferChoose => '部分を選ぶ';

  @override
  String get partsOfferNotNow => '今はしない';

  @override
  String get insideGenre => 'この中身';

  @override
  String nOfSixOn(int n, int total) {
    return '$totalつ中$nつオン';
  }

  @override
  String get offInYourMix => 'ミックスに入っていません';

  @override
  String continueGenresOn(int on, int total) {
    return '続ける · $total中$onジャンルがオン';
  }

  @override
  String get mixRarely => 'まれに';

  @override
  String get mixSometimes => 'ときどき';

  @override
  String get mixOften => 'よく';

  @override
  String get mixALot => 'たくさん';

  @override
  String get mixFull => 'いっぱい';

  @override
  String get forYouChip => 'あなた向け';

  @override
  String get againChip => 'もう一度';

  @override
  String get magicLine =>
      '毎日5枚、あなたのために選んだカード。あなたのミックスから、あなたのレベルで、間違えたカードは戻ってきます。明日から。';

  @override
  String get plusCardHeadline => '5枚すべてを、あなたのものに。';

  @override
  String get plusCardLine => 'あなたのミックスから、あなたのレベルで毎日5枚。あなたの旅。アーカイブすべて。';

  @override
  String get archiveBeforeThisWeek => '今週より前のすべて';

  @override
  String get weekKeptThreeOwn => '7日連続：明日は5枚のうち3枚があなたのカード。';

  @override
  String get weekKeptSundayFourOwn => '7日連続で、明日は日曜日：5枚のうち4枚があなたのカード。';

  @override
  String get topOfTheWeek => '今週のトップ';

  @override
  String get topOfTheMonth => '今月のトップ';

  @override
  String topIn(String subject) {
    return '$subjectのトップ';
  }

  @override
  String get topLineWeek => '過去7日間で、いちばんいいね・保存・話されたカード';

  @override
  String get topLineMonth => '過去30日間で、いちばんいいね・保存・話されたカード';

  @override
  String get topWeek => '週';

  @override
  String get topMonth => '月';

  @override
  String topReaders(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n人');
    return '$_temp0';
  }

  @override
  String get topPicksTitle => 'Astuteのおすすめ';

  @override
  String get topPicksLine => 'はじめの一枚に。';

  @override
  String get readMark => '既読';

  @override
  String get lovedSinceTheStart => 'はじまりから愛されたカード';

  @override
  String lovedIn(String subject) {
    return '$subjectで愛されたカード';
  }

  @override
  String get lovedLine => '読者がいちばん残したカードで、あなたがまだ読んでいないもの';

  @override
  String get forYouShelf => 'あなたへ';

  @override
  String get forYouLine => 'あなたの読み方が最初に置くもの';

  @override
  String get cardComing => '読み込み中';

  @override
  String get cardNoSignal => '接続がありません';

  @override
  String get cardNoSignalLine => 'オンラインに戻ると表示されます。';

  @override
  String get exploreOffline => 'オフラインです。これは最後に読み込んだ「探す」です。';

  @override
  String get askYourselfCaps => '自分に問う';

  @override
  String get themeMyths => '覆される神話';

  @override
  String get themeMythsLine => 'ほとんどの人が信じていること、そしてその誤り';

  @override
  String get themeParadoxes => 'パラドックス';

  @override
  String get themeParadoxesLine => '両方とも真であるはずのない二つの真実';

  @override
  String get themeNumbers => '驚きの数字';

  @override
  String get themeNumbersLine => '数字そのものが意外な結末';

  @override
  String get themePractical => '今日使える';

  @override
  String get themePracticalLine => '今夜までに試せること、会話のネタになること';

  @override
  String get themeOrigins => 'その始まり';

  @override
  String get themeOriginsLine => '毎日使うものの起源';

  @override
  String get themeStories => '本当にあった話';

  @override
  String get themeStoriesLine => '実際に起きたこと';

  @override
  String get storyHint => 'タップで次へ・長押しで一時停止';

  @override
  String get storyTapOn => 'タップで次へ';

  @override
  String get storyPrevious => '前へ';

  @override
  String get storyClose => 'ストーリーを閉じる';

  @override
  String get storySave => '保存';

  @override
  String get storySaved => '保存済み';

  @override
  String get storyShare => '共有';

  @override
  String get storyOpenCard => 'カードを開く';

  @override
  String get themeDebates => 'どちらにつく？';

  @override
  String get themeDebatesLine => '正解はない、より良い論拠があるだけ';

  @override
  String get themeWorkItOut => '計算してみよう';

  @override
  String get themeWorkItOutLine => 'カードが答えを言う前に、数字を当てよう';

  @override
  String get themeSeen => '見て分かる';

  @override
  String get themeSeenLine => '要点を描くカード';

  @override
  String get themeSharpest => '鋭い人へ';

  @override
  String get themeSharpestLine => 'いちばん難しいカード';

  @override
  String get themePast0 => '古代の世界';

  @override
  String get themePast1 => '17〜19世紀';

  @override
  String get themePast2 => '前世紀';

  @override
  String get themePastLine => '来るたびに違う時代';

  @override
  String get themePlace0 => 'アジアと中東';

  @override
  String get themePlace1 => '南北アメリカ';

  @override
  String get themePlace2 => 'ヨーロッパ';

  @override
  String get themePlaceLine => '来るたびに違う地域';

  @override
  String get themeTrueOrFalse => '正しい？間違い？';

  @override
  String get themeTrueOrFalseLine => 'めくる前に決めて。ほとんどの人が間違えます';

  @override
  String get themeReasoning => '考えるだけ';

  @override
  String get themeReasoningLine => '覚えることはなし。考え方だけ';

  @override
  String get themeIdeas => '大きなアイデア';

  @override
  String get themeIdeasLine => '物事の背後にある理論を一つずつ';

  @override
  String get themeCurious => 'ただの好奇心';

  @override
  String get themeCuriousLine => '「なぜ」を知る楽しみのために';

  @override
  String get themeMoving => 'いま動いていること';

  @override
  String get themeMovingLine => 'いま変わりつつあることと、その意味';

  @override
  String get themeHowItWorks => '本当の仕組み';

  @override
  String get themeHowItWorksLine => '毎日見ているものの裏にある仕組み';

  @override
  String get themePuzzles => 'パズル';

  @override
  String get themePuzzlesLine => 'ペンと1分で解ける謎';

  @override
  String weekRecapMore(int n) {
    return 'Astute+で今週のカードをあと$n枚';
  }

  @override
  String get weekReviewTitle => '今週の復習';

  @override
  String get weekReviewLine => '今週のカードの問いです。もう一度答えてみましょう。そうして記憶に残ります。';

  @override
  String get weekReviewGo => '復習する';

  @override
  String get weekReviewNone => '今週読んだカードは、ここで復習できます。';

  @override
  String get plusInTheApp =>
      'Astute+ はアプリで利用できます。iPhone か Android に Astute をダウンロードして無料体験を始めましょう。';

  @override
  String get purchaseComplete => '購入が完了しました。';

  @override
  String get trialStartedTitle => '無料体験が始まりました。';

  @override
  String get successWelcome => 'Astute+へようこそ。今日の5枚のカードが用意できました。';

  @override
  String successWelcomeNamed(String name) {
    return 'Astute+へようこそ、$nameさん。今日の5枚のカードが用意できました。';
  }

  @override
  String get successWelcomeTomorrow => 'Astute+へようこそ。明日の5枚は、すべてあなたのためのカードです。';

  @override
  String successWelcomeTomorrowNamed(String name) {
    return 'Astute+へようこそ、$nameさん。明日の5枚は、すべてあなたのためのカードです。';
  }

  @override
  String get successFiveCards => '1日5枚のカード';

  @override
  String get successArchive => 'すべてのアーカイブ';

  @override
  String successPlanName(String plan) {
    return 'Astute+ $plan';
  }

  @override
  String successFreeUntil(String date, String price, String suffix) {
    return '$dateまで無料、その後$price$suffix';
  }

  @override
  String successRenewsLine(String date, String price, String suffix) {
    return '$dateに更新 · $price$suffix';
  }

  @override
  String get successReceipt => 'レシート';

  @override
  String get letsStart => 'はじめよう';

  @override
  String successFootFirstCharge(String date) {
    return '初回請求は$date · いつでも解約可能';
  }

  @override
  String successFootRenews(String date) {
    return '$dateに更新 · いつでも解約可能';
  }

  @override
  String get tryToday => '今日やってみる';

  @override
  String minutesShort(int n) {
    return '$n分';
  }

  @override
  String get sideOr => 'または';

  @override
  String get nextStep => '次のステップ';

  @override
  String get showAllSteps => 'すべて表示';

  @override
  String get revealSeePicture => '図を見る';

  @override
  String get revealPlayScene => '自分で試す';

  @override
  String get revealBackToAnswer => '答えに戻る';

  @override
  String get revealShowWorking => '考え方を見る';

  @override
  String get sceneLockIn => '決定';

  @override
  String get placeItDrag => '目盛りに沿ってドラッグ。';

  @override
  String get placeItHappy => 'これでいい？';

  @override
  String get placeItEstimate => 'あなたの見積もり';

  @override
  String get placeItNotSet => '未設定';

  @override
  String get placeItLock => '見積もりを確定';

  @override
  String get sceneYou => 'あなた';

  @override
  String get sceneTruth => '正解';

  @override
  String get sceneTryAgain => 'もう一度';

  @override
  String get sceneDrawHint => '指で予想を描いてください';

  @override
  String get sceneHoldHint => '長押し';

  @override
  String get sceneSwipeHint => 'スワイプかタップ';

  @override
  String get sceneCluesHint => '今選ぶか、次の手がかりをめくる';

  @override
  String get sceneNextClue => '次の手がかり';

  @override
  String get sceneTranslateHint => '印のある言葉をタップ';

  @override
  String get sceneTrickHint => 'だましている部分をタップ';

  @override
  String get sceneWhyHint => 'タップを続けて根っこまで';

  @override
  String get sceneTapToPick => '選んでタップ';

  @override
  String get sceneShowMe => '見せて';

  @override
  String get sceneYourGuess => 'あなたの予想';

  @override
  String sceneNOfM(int n, int m) {
    return '$m中$n';
  }

  @override
  String get reportProblem => '問題を報告';

  @override
  String get reportedThanks => '報告しました。ありがとうございます。';

  @override
  String get reportTitle => 'このカードの何が問題ですか？';

  @override
  String get reportLead => '報告はすべて出典と照らし合わせて確認し、カードを直します。';

  @override
  String get reportFact => '事実が間違っている';

  @override
  String get reportAnswer => '正解とされた答えが間違っている';

  @override
  String get reportSource => '出典が裏付けていない';

  @override
  String get reportUnclear => 'わかりにくい';

  @override
  String get reportTypo => '誤字や表示の崩れ';

  @override
  String get reportOther => 'その他';

  @override
  String get reportNoteHint => '確認に役立つこと（任意）';

  @override
  String get reportSend => '送信';

  @override
  String get reportSentToast => 'ありがとうございます。確認します。';

  @override
  String get journeyPointsOff => 'ポイントのずれ';

  @override
  String journeyOffNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'あと$n回、確信度つきで答えると測れます。',
    );
    return '$_temp0';
  }

  @override
  String get journeyYourScore => 'あなたのスコア';

  @override
  String journeyPointsUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'ポイント');
    return '$_temp0';
  }

  @override
  String journeyGainedIn(String n) {
    return '4週間で+$n';
  }

  @override
  String journeyWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今週はここまでで$nポイント獲得しました。',
    );
    return '$_temp0';
  }

  @override
  String journeyWeekOf(int n, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$dateの週は$nポイント獲得しました。',
    );
    return '$_temp0';
  }

  @override
  String journeyCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n枚',
      one: '1枚',
    );
    return '$_temp0';
  }

  @override
  String journeyScoreCaption(String date) {
    return '$dateから、毎週末時点のスコアです。点をタップするとその週を表示します。';
  }

  @override
  String journeyLevelOf(int n, int of) {
    return 'レベル$n / $of';
  }

  @override
  String journeyStepFrom(String what, String rung) {
    return '$what\n「$rung」まで';
  }

  @override
  String journeyToGoCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'あと$n枚',
      one: 'あと1枚',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoAnswers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'あと$n回答',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '確信度つきであと$n回答',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoHeld(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'あと$n枚定着',
    );
    return '$_temp0';
  }

  @override
  String journeyToGoPoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'あと$nポイント',
    );
    return '$_temp0';
  }

  @override
  String get journeyWorth => '換算すると';

  @override
  String journeyBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n冊');
    return '$_temp0';
  }

  @override
  String journeyOrDocumentaries(int h) {
    return 'またはドキュメンタリー$h時間';
  }

  @override
  String journeyToFirstBook(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '最初の1冊まであと$n枚',
    );
    return '$_temp0';
  }

  @override
  String get journeyInARow => '連続';

  @override
  String journeyDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日',
      one: '1日',
    );
    return '$_temp0';
  }

  @override
  String journeyBestActive(int best, int active, int days) {
    return '最高$best日 · $days日中$active日';
  }

  @override
  String journeySubjectsOf(int n, int of) {
    return '$n / $of';
  }

  @override
  String journeySubjectsDashed(String month) {
    return '分野 · 点線：$month';
  }

  @override
  String get journeySubjects => '分野';

  @override
  String get journeyHowHard => '難しさ';

  @override
  String get journeyOfThree => '/ 3';

  @override
  String get journeyHardNow => 'あなたが開いたカード。';

  @override
  String journeyHardThen(String v, String month) {
    return 'あなたが開いたカード。$monthは$v';
  }

  @override
  String get journeyReadingTime => '読書時間';

  @override
  String journeyHoursMinutes(int h, String m) {
    return '$h時間$m分';
  }

  @override
  String journeyMinutes(int m) {
    return '$m分';
  }

  @override
  String journeyMinAWeek(int now, int was) {
    return '週$now分、最初は$was分';
  }

  @override
  String journeyMinThisWeek(int m) {
    return '今週$m分';
  }

  @override
  String journeyPointsOffFrom(int was) {
    return 'ポイントのずれ、最初は$was';
  }

  @override
  String journeyRungOrLess(String rung, int n) {
    return '$rung · $n以下';
  }

  @override
  String get journeyRightWhenSure => '確信時の正解率';

  @override
  String journeyFromIn(String v, String month) {
    return '$monthの$vから';
  }

  @override
  String get journeyMovesTitle => '見抜ける型';

  @override
  String get journeySureEmpty => '80%以上の確信で答えると表示されます。';

  @override
  String get journeyMovesEmpty => '2枚のカードで型を見抜くと表示されます。';

  @override
  String get journeyMissedEmpty => '2つ目の分野で6回答えると測れます。';

  @override
  String get journeyFillsAsYouRead => '読むほどに埋まっていきます。';

  @override
  String journeyOfN(int n) {
    return '/ $n';
  }

  @override
  String journeyNewest(String name) {
    return '最新：$name';
  }

  @override
  String journeyStillWithYou(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'まだ覚えているカード',
    );
    return '$_temp0';
  }

  @override
  String journeyRecallDays(int right, int of, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日後に',
    );
    return '$_temp0$of枚中$right枚';
  }

  @override
  String journeyRecallWeeks(int right, int of, int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks週間後に',
    );
    return '$_temp0$of枚中$right枚';
  }

  @override
  String journeyActiveDays(int active, int days) {
    return '$days日中$active日';
  }

  @override
  String get journeyMostlyMorning => '主に朝';

  @override
  String get journeyMostlyAfternoon => '主に午後';

  @override
  String get journeyMostlyEvening => '主に夜';

  @override
  String get journeyMostlyNight => '主に深夜';

  @override
  String get journeyInTime => '時代';

  @override
  String journeyYears(int n) {
    final intl.NumberFormat nNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String nString = nNumberFormat.format(n);

    return '$nString年';
  }

  @override
  String journeyFromEra(String era) {
    return '$eraから今年まで';
  }

  @override
  String get journeyEraAncient => '古代';

  @override
  String get journeyEraMedieval => '中世';

  @override
  String get journeyEraEarlyModern => '16世紀';

  @override
  String get journeyEraNineteenth => '19世紀';

  @override
  String get journeyEraTwentieth => '20世紀';

  @override
  String get journeyEraRecent => '2000';

  @override
  String get journeyInPlace => '地域';

  @override
  String journeyRegions(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n地域');
    return '$_temp0';
  }

  @override
  String journeyPlacesAndSpace(String list) {
    return '$listと宇宙';
  }

  @override
  String get journeyRegionAmericas => '南北アメリカ';

  @override
  String get journeyRegionEurope => 'ヨーロッパ';

  @override
  String get journeyRegionAsia => 'アジア';

  @override
  String get journeyRegionOceania => 'オセアニア';

  @override
  String get journeyRegionAfrica => 'アフリカ';

  @override
  String get journeyRegionMiddleEast => '中東';

  @override
  String get journeyTopics => 'トピック';

  @override
  String journeyMet(int n) {
    return '$n個に出会った';
  }

  @override
  String journeyTopicsMost(int n, String subject) {
    return 'うち$n個が$subject';
  }

  @override
  String get journeyWords => '用語';

  @override
  String journeyNew(int n) {
    return '新出$n語';
  }

  @override
  String get anotherOne => '別のカード';

  @override
  String answerIs(String said) {
    return '答え：$said';
  }

  @override
  String get answeredAlready => '回答済み';

  @override
  String get anyCard => 'どの分野、どの棚からでも、1枚';

  @override
  String betN(int n) {
    return '$nを賭ける';
  }

  @override
  String get betWord => '賭ける';

  @override
  String get biggerLabel => '大きい';

  @override
  String get biggerYouGotIt => '大きい・正解';

  @override
  String cameBackAfterDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n日後');
    return '$_temp0';
  }

  @override
  String get cameBackAfterWeek => '1週間後';

  @override
  String cameBackAfterWeeks(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n週間後',
    );
    return '$_temp0';
  }

  @override
  String get check => '答え合わせ';

  @override
  String closerDone(String said, int right, int steps) {
    return '答えは$said。$steps回中$right回正解。';
  }

  @override
  String closerNoLess(String v) {
    return 'いいえ、$vより少ない。';
  }

  @override
  String closerNoMore(String v) {
    return 'いいえ、$vより多い。';
  }

  @override
  String get closerStart => '3ステップで絞り込もう。';

  @override
  String closerYesLess(String v) {
    return '正解、$vより少ない。';
  }

  @override
  String closerYesMore(String v) {
    return '正解、$vより多い。';
  }

  @override
  String get didYouKnow => '知ってた？';

  @override
  String get didYouKnowLine => 'めくって、それから：初耳？知ってた？';

  @override
  String get dragToSet => 'ドラッグで設定';

  @override
  String get dykAgain => 'もう一度';

  @override
  String dykKnew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '知っていたのは$n枚',
      zero: '知っていたのは0枚',
    );
    return '$_temp0';
  }

  @override
  String dykNew(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '初耳は$n枚',
      zero: '今日は初耳なし',
    );
    return '$_temp0';
  }

  @override
  String get eraShortAncient => '古代';

  @override
  String get eraShortEarlyModern => '1500–1800年';

  @override
  String get eraShortMedieval => '中世';

  @override
  String get eraShortNineteenth => '1800年代';

  @override
  String get eraShortRecent => '2000年代';

  @override
  String get eraShortTwentieth => '1900年代';

  @override
  String get fewCards => '数枚で分かる';

  @override
  String get fewCardsLine => '1枚では説明しきれないときに';

  @override
  String get firstLabel => '始まり';

  @override
  String get forYouNow => '今のあなたに';

  @override
  String get hardBadge => '難問';

  @override
  String hidesIn(String where) {
    return '場所：$where';
  }

  @override
  String get howSure => 'どれくらい確かで、なぜそう思う？';

  @override
  String inRange(int pts, String said) {
    return '範囲内：+$ptsポイント。答えは$said。';
  }

  @override
  String inYourMoves(int n) {
    return 'あなたの手 · $n回';
  }

  @override
  String itIs(String said) {
    return '答えは$said。';
  }

  @override
  String get knewIt => '知ってた';

  @override
  String get less => '少ない';

  @override
  String get lookFirst => '見出しを信じる前に、グラフを見よう。';

  @override
  String minutesLabel(int n) {
    return '$n分';
  }

  @override
  String missedRange(String said) {
    return '外れ：答えは$said。';
  }

  @override
  String get modeBigger => 'どっちが大きい？';

  @override
  String get modeCloser => 'だんだん近づく';

  @override
  String get modePick => '1つ選ぶ';

  @override
  String get modeRange => '範囲に賭ける';

  @override
  String get modeSlide => '動かす';

  @override
  String get modeStake => '賭けてみる';

  @override
  String get monthShelfLine => '毎月新しい分野、みんな同じ';

  @override
  String moodMeta(int cards, int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards枚',
    );
    return '$_temp0 · $minutes分';
  }

  @override
  String get moodTime => '使える時間';

  @override
  String get moodTitle => '気分と時間で';

  @override
  String get moodTone => 'トーン';

  @override
  String get more => '多い';

  @override
  String moreOrLess(String v) {
    return '$vより多い？少ない？';
  }

  @override
  String get moveComparedToWhat => '多い？少ない？';

  @override
  String get moveComparedToWhatLine => '「30%アップ」は、何と比べてなのかが分かるまで何の意味もない';

  @override
  String get askingTitle => '分野ごとに1問';

  @override
  String askingIn(String subject) {
    return '$subjectの問題';
  }

  @override
  String get askingLine => 'みんな同じ。まず答えて、それから理由を';

  @override
  String get moveSampling => 'データから抜けているのは誰？';

  @override
  String get moveSamplingLine => 'どの統計にも、数えられる人と漏れる人がいる。誰が抜けたかで、答えはひっくり返る';

  @override
  String nOfM(int at, int of) {
    return '$at/$of';
  }

  @override
  String get newMove => 'はじめての手';

  @override
  String get newToMe => '初耳';

  @override
  String get notEnoughPoints => 'ポイント不足';

  @override
  String get notSureLine => 'Astuteのどこかから1枚';

  @override
  String get notSureTitle => 'どこから始めるか迷ったら';

  @override
  String get openWord => '開く';

  @override
  String get pickOneFirst => 'まず1つ選んで';

  @override
  String rangeWidth(int w, int pts) {
    return '±$w・${pts}pt';
  }

  @override
  String get rightLastTime => '前回は正解';

  @override
  String get sayFalse => '間違い';

  @override
  String get sayTrue => '正しい';

  @override
  String get seriesAnchors => '第一印象のわな';

  @override
  String get seriesGrowth => '暴走する数字';

  @override
  String seriesMeta(int n, int m) {
    return '$n枚 · 約$m分';
  }

  @override
  String get seriesOdds => 'うそをつく確率';

  @override
  String get seriesRetold => '語り直される歴史';

  @override
  String seriesStrand(String name) {
    return '数枚でわかる「$name」';
  }

  @override
  String get seriesStudies => '研究がまどわせる理由';

  @override
  String showAllN(int n) {
    return '$n枚すべて表示';
  }

  @override
  String get showFewer => '少なく表示';

  @override
  String get sixtyAgain => 'もう一度';

  @override
  String sixtyIn(int s) {
    return '$s秒で';
  }

  @override
  String get sixtyLine => '正しい？間違い？を8問。直感で';

  @override
  String get sixtyPerfect => '8問すべて正解。';

  @override
  String sixtyScore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'ここまで$n問正解',
      zero: 'まだ正解なし',
    );
    return '$_temp0';
  }

  @override
  String get sixtySecondsFor => '秒で\n正誤8問';

  @override
  String sixtySecondsLeft(int s) {
    return '$s秒';
  }

  @override
  String get sixtyStart => 'スタート';

  @override
  String get sixtyTimeUp => '時間切れまでに';

  @override
  String get sixtyTitle => '60秒';

  @override
  String slideOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nポイントずれ。',
      zero: 'ぴったり。',
    );
    return '$_temp0';
  }

  @override
  String get stakeLabel => '賭け金';

  @override
  String stepOf(int at, int of) {
    return 'ステップ $at/$of';
  }

  @override
  String get surpriseMe => 'おまかせ';

  @override
  String get tapIfBigger => '大きいならタップ';

  @override
  String get tapToTurn => 'タップでめくる';

  @override
  String get tfRight => '正解。理由はカードで。';

  @override
  String tfWrong(String side) {
    return '答えは「$side」。理由はカードで。';
  }

  @override
  String theAnswer(String said) {
    return '答え：$said。';
  }

  @override
  String leanHint(String or) {
    return '「$or」を自分の立場までスライド';
  }

  @override
  String leanHow(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '1': '少し',
      '2': 'どちらかといえば',
      '3': 'はっきり',
      'other': '完全に',
    });
    return '$_temp0';
  }

  @override
  String leanSays(String side, String how) {
    return '$side（$how）';
  }

  @override
  String leanTook(String side) {
    return '選んだのは$side';
  }

  @override
  String leanVerdict(String says) {
    return '$says。反対側の意見はカードで。';
  }

  @override
  String get spotTitle => '間違いを見つけよう';

  @override
  String get spotLine => '4つの主張。3つは正しく、1つは間違い。';

  @override
  String get spotPrompt => '間違いだと思うものをタップ';

  @override
  String get spotConfirm => 'これが間違い';

  @override
  String get spotFound => '正解。残りの3つは正しい。';

  @override
  String get spotMissed => 'それは正しい。間違いは取り消し線のもの。';

  @override
  String get spotWhy => 'どれかをタップして理由を読もう';

  @override
  String get spotYours => 'あなたの選択';

  @override
  String get todayLabel => '今日';

  @override
  String get toneCurious => '好奇心';

  @override
  String get toneLight => '気軽に';

  @override
  String get toneSerious => 'まじめに';

  @override
  String get toneTough => '手ごわい';

  @override
  String get unmaskBack => '元のグラフに戻す';

  @override
  String get unmaskFlipped => '正しい向きに直す';

  @override
  String get unmaskLine => '同じ数字、違う見え方';

  @override
  String get unmaskStretched => '公平な目盛りにする';

  @override
  String get unmaskTitle => 'グラフの正体';

  @override
  String get unmaskTotals => '公平に比べる';

  @override
  String get unmaskTruncated => '軸をゼロから始める';

  @override
  String get unmaskWindow => '全期間を表示';

  @override
  String get unmaskMisleadTitle => '誤解を招くグラフ';

  @override
  String get unmaskMisleadLine => '数字は正しい。仕掛けは描き方にある。';

  @override
  String get unmaskAsk => 'このグラフは誤解を招く。どこか分かる？';

  @override
  String get unmaskShowTrick => '仕掛けを見る';

  @override
  String get unmaskHideTrick => '仕掛けを隠す';

  @override
  String get unmaskOriginal => '元のグラフ';

  @override
  String get unmaskCorrected => '修正後';

  @override
  String unmaskTrickTruncated(String from) {
    return '軸がゼロではなく$fromから始まっている。';
  }

  @override
  String unmaskTrickZoomed(String low, String high) {
    return '軸が$lowから$highまでしかないので、小さな変化が大きく見える。';
  }

  @override
  String unmaskTrickWide(String low, String high) {
    return '軸が$lowから$highまであるので、実際の変化が平らに見える。';
  }

  @override
  String unmaskTrickWindow(String shown, String all) {
    return 'データは$allあるのに、$shownしか見せていない。';
  }

  @override
  String get unmaskTrickTotals => '公平な尺度ではなく、単純な合計を比べている。';

  @override
  String get unmaskTrickFlippedRise => '軸が上下逆さまなので、増加が減少に見える。';

  @override
  String get unmaskTrickFlippedFall => '軸が上下逆さまなので、減少が増加に見える。';

  @override
  String get whatIfTrue => 'もし本当なら？';

  @override
  String get whatIfTrueLine => '閉じたあとも考えさせるカード';

  @override
  String get whatYouBelieve => '信じていること';

  @override
  String get wrongLastTime => '前回は不正解';

  @override
  String youLose(int n) {
    return '$n失いました。';
  }

  @override
  String youWin(int n) {
    return '$n獲得！';
  }

  @override
  String get yourPick => 'あなたの選択';

  @override
  String placeNearYou(String place) {
    return 'あなたの近く · $place';
  }

  @override
  String placeYourRegion(String place) {
    return 'あなたの地域 · $place';
  }

  @override
  String placeYourCountry(String place) {
    return 'あなたの国 · $place';
  }

  @override
  String get sundayOneMore => '日曜日：あなたのためにもう1枚';

  @override
  String get whereYouLive => 'あなたの住む場所';

  @override
  String get whereYouLiveLine => 'まずあなたの街、次に地域、それから国';

  @override
  String get whereYouLiveAsk =>
      'あなたの街、地域、国についてのカード。多くても1日1枚、そしてこの棚。保存するのは街だけで、あなたが正確にどこにいるかは決して保存しません。';

  @override
  String get whereYouLiveSwitchOn => 'オンにする';

  @override
  String get gateUpdateTitle => 'Astute をアップデート';

  @override
  String gateUpdateLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': '新しいバージョンが App Store で待っています',
      'google': '新しいバージョンが Google Play で待っています',
      'other': '新しいバージョンがストアで待っています',
    });
    return 'このバージョンはこれ以上使えません。$_temp0。カードも連続記録も、そのまま引き継がれます。';
  }

  @override
  String get gateUpdateButton => 'アップデート';

  @override
  String get gateSoftTitle => 'Astute の新しいバージョンができました';

  @override
  String gateSoftLine(String store) {
    String _temp0 = intl.Intl.selectLogic(store, {
      'apple': 'App Store で待っています。',
      'google': 'Google Play で待っています。',
      'other': 'ストアで待っています。',
    });
    return '$_temp0アップデートはすぐに終わり、カードも連続記録もそのままです。';
  }

  @override
  String get gateSoftLater => 'あとで';

  @override
  String get gatePauseTitle => 'Astute は少しだけ休憩中です';

  @override
  String get gatePauseLine =>
      '裏側で不具合を直しています。これまでの記録はすべて無事です。少し時間をおいてから、もう一度お試しください。';

  @override
  String get gatePauseTrying => 'もう一度試しています…';

  @override
  String get gatePauseStill => 'まだ休憩中です。数分後にもう一度お試しください。';

  @override
  String purposeReadOrDoCount(int toDo, int toRead) {
    return 'やる$toDo枚、読む$toRead枚';
  }

  @override
  String purposeShelfCount(int toDo, int toRead) {
    return 'やる$toDo · 読む$toRead';
  }

  @override
  String get purposeFilterToRead => '読む';

  @override
  String get purposeFilterToDo => 'やる';

  @override
  String purposeVerb(String verb) {
    String _temp0 = intl.Intl.selectLogic(verb, {
      'trueFalse': '正しい？間違い？',
      'pick': '1つ選ぶ',
      'typeNumber': '数字を入れる',
      'bet': '数字に賭ける',
      'side': 'どちらかを選ぶ',
      'youFirst': 'まず自分で',
      'moveIt': '動かして見る',
      'whatNext': '次に何が起こる？',
      'spotTrick': 'トリックを見抜く',
      'drawIt': '描いてみる',
      'sortThem': '仕分ける',
      'putInOrder': '順番に並べる',
      'holdIt': '長押しする',
      'growSample': 'サンプルを増やす',
      'askWhy': 'なぜかを問う',
      'sayPlainly': 'やさしく言い換える',
      'pairUp': '組み合わせる',
      'followClues': '手がかりをたどる',
      'look': 'ただ見る',
      'listen': '聴く',
      'other': '$verb',
    });
    return '$_temp0';
  }

  @override
  String purposeVerbRead(int n) {
    return '読む · $n分';
  }

  @override
  String get purposeCommitNote =>
      'ここで答えてから、カードを開いて合っていたか確かめよう。自分で決めた答えは、長く記憶に残る。';

  @override
  String get purposeCommitTitle => 'まず答える';

  @override
  String get purposeCommitLine => '考えを決めてから、カードを開こう';

  @override
  String get purposeInYourHeadLine => '頭の中でたどり着く数字';

  @override
  String get purposeInYourHead => '頭の中で';

  @override
  String get purposeMoveKicker => 'ひとつの手';

  @override
  String purposeMoveNew(int points) {
    return 'はじめて · 身につけたら+$points';
  }

  @override
  String purposeMoveName(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': '基準率',
      'survivorship': '生存者バイアス',
      'regression': '平均への回帰',
      'confirmation': '確証バイアス',
      'anchoring': 'アンカリング',
      'sampling': 'サンプル',
      'confounding': '交絡',
      'counterfactual': '何と比べて',
      'multipleComparisons': '何度も試す',
      'availability': '利用可能性',
      'sunkCost': 'サンクコスト',
      'conjunction': '連言',
      'conditional': '条件付き確率',
      'independence': '独立',
      'coincidence': '偶然の一致',
      'exponential': '指数関数的成長',
      'reflection': 'とっさの答え',
      'simpson': '集計',
      'estimation': '見積もり',
      'computation': '計算する',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveLine(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': '検査の正確さは、あなたが当てはまる確率ではない',
      'survivorship': '手元のデータは、生き残ったデータだ',
      'regression': '極端な値は、ひとりでに平均へ戻る',
      'confirmation': '「はい」を探すのは検証ではない',
      'anchoring': '最初に聞いた数字が、その後のすべてを動かす',
      'sampling': '誰がサンプルに入ったかで、言えることが決まる',
      'confounding': '別の何かが両方を引き起こしているのかも',
      'counterfactual': '比べる相手がなければ、変化は何も語らない',
      'multipleComparisons': 'たくさん試せば、どれかは通る',
      'availability': '思い浮かべやすいことが、よくあることとは限らない',
      'sunkCost': '使ったものは戻らない。決められるのは残りだけ',
      'conjunction': '細部は話をもっともらしくし、確率を下げる',
      'conditional': '教えられたことで、確率は変わる',
      'independence': '偶然には記憶がない',
      'coincidence': '試行が多ければ、まれなこともよく起こる',
      'exponential': '倍々に増えることは、誰の直感にもない',
      'reflection': '真っ先に浮かんだ答えこそ、確かめるべき答え',
      'simpson': '全体は、どの部分も傾かない方へ傾くことがある',
      'estimation': '答えようのない問いを、見積もれる部分に分ける',
      'computation': '最後まで解き切れる問題',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String purposeMoveAsk(String move) {
    String _temp0 = intl.Intl.selectLogic(move, {
      'baseRate': 'そもそも、どれくらいありふれていた？',
      'survivorship': 'データに入らなかったものは？',
      'regression': '極端な値が戻っただけでは？',
      'confirmation': '何があれば自分の間違いがわかる？',
      'anchoring': '最初に出た数字はどれ？',
      'sampling': '誰が数えられた？',
      'confounding': '両方を引き起こすほかの何かは？',
      'counterfactual': '何と比べて？',
      'multipleComparisons': 'いくつ試した？',
      'availability': 'よくあることか、思い浮かべやすいだけか？',
      'sunkCost': 'ここから決められることは何？',
      'conjunction': '細部が増えるたびに、確率は下がっていない？',
      'conditional': 'それを知ると何が変わる？',
      'independence': '前の結果は次に影響する？',
      'coincidence': 'チャンスは何回あった？',
      'exponential': 'もう一度倍になったらどうなる？',
      'reflection': '最初の答えで本当に合っている？',
      'simpson': 'どの部分も同じ方向に傾いている？',
      'estimation': '途中で何を見積もれる？',
      'computation': '一歩ずつ計算できる？',
      'other': '$move',
    });
    return '$_temp0';
  }

  @override
  String get purposeStepAbove => '一段上へ';

  @override
  String get purposeStepAboveLine => 'いつも読むものより少し難しい';

  @override
  String purposeThinTitle(String subject) {
    return 'あまり読んでいない：$subject';
  }

  @override
  String purposeThinLine(int percent, String subject) {
    return '$subjectは$percent%しか読んでいない。いちばん少ない';
  }

  @override
  String get purposeOtherSide => '反対の側';

  @override
  String get purposeOtherSideLine => 'あなたはどちらかを選んだ。その反論でいちばん強いものを';

  @override
  String purposeYouSaid(String side) {
    return 'あなたは$side';
  }

  @override
  String purposeCaseFor(String side) {
    return '「$side」側の言い分';
  }

  @override
  String get purposeMechanism => '仕組み';

  @override
  String purposeMovingUpdated(String date) {
    return '$date更新';
  }

  @override
  String get purposeMovingYears => '数年で変わるかも';

  @override
  String get purposeMovingMonths => '今年中に変わるかも';

  @override
  String get purposeWhy => 'なるほど、そういうことか';

  @override
  String get purposeWhyLine => 'ひとつの仕組みを、腑に落ちるまで';

  @override
  String purposeWhyBand(int n) {
    return '理由 · $n分';
  }

  @override
  String get purposeMe => 'これは自分だ';

  @override
  String get purposeMeLine => '気づかずにやっていること';

  @override
  String get purposeMeFooter => '自分のことだと思うカードに印をつけよう。';

  @override
  String purposeMeMarked(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '「これは自分だ」をつけたカード：$n枚。',
    );
    return '$_temp0';
  }

  @override
  String get purposeAboutYou => '知らなかった、しかも自分のこと';

  @override
  String get purposeAboutYouLine => 'あなたの体、健康、確率';

  @override
  String get purposeHeadline => '見出しの中に';

  @override
  String get purposeHeadlineLine => '実際よりよく聞こえる研究や主張';

  @override
  String get purposeTheClaim => '主張';

  @override
  String get purposeNumber => '数字の中に';

  @override
  String get purposeNumberLine => 'もう一度見直したい確率と割合';

  @override
  String get purposeOutOfWhat => '何のうち？';

  @override
  String get purposeOffer => 'お得な話の中に';

  @override
  String get purposeOfferLine => '値段、取引、そして本当に払うのは誰か';

  @override
  String get purposeArgument => '議論の中に';

  @override
  String get purposeArgumentLine => '推論がつまずくところ';

  @override
  String purposeKeepHeading(String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '1': 'これらの大半を見抜く、ひとつの問い',
      '2': 'これらの大半を見抜く、ふたつの問い',
      '3': 'これらの大半を見抜く、みっつの問い',
      '4': 'これらの大半を見抜く、よっつの問い',
      '5': 'これらの大半を見抜く、いつつの問い',
      'other': 'これらの大半を見抜く、$nつの問い',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeAbout(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'お金',
      'work': '仕事と時間',
      'clock': '時間',
      'body': 'あなたの体',
      'relationships': '人間関係',
      'belief': '信じていること',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeQuestion(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': '本当に使っているものにお金を払っている？',
      'work': '明日を始めやすくするには？',
      'clock': '自分の時間は本当はどこへ行っている？',
      'body': '体について知っていることは、今も正しい？',
      'relationships': '身近な人が本当に必要としているものは？',
      'belief': 'どれくらい確かで、なぜそう思う？',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String purposeLifeChip(String topic) {
    String _temp0 = intl.Intl.selectLogic(topic, {
      'money': 'お金',
      'work': '仕事',
      'clock': '時間',
      'body': '体',
      'relationships': '人間関係',
      'belief': '信じていること',
      'other': '$topic',
    });
    return '$_temp0';
  }

  @override
  String get purposeLifeAsk => '何について、いい問いがほしい？';

  @override
  String get purposeLifeFooter => '好きなだけ選ぶと、それを問うカードがここに出てくる。';

  @override
  String get purposeSpotTrick => 'トリックを見抜く';

  @override
  String get purposeSpotTrickLine => 'どの問いなら見抜ける？';

  @override
  String get purposePlayed => '今日あそんだもの';

  @override
  String get purposePlayedOff => '平均のずれ（ポイント）';

  @override
  String get purposePlayedTricks => '見抜いたトリック';

  @override
  String get purposePlayedAnswered => '棚で答えた';

  @override
  String get purposePlayedFooter => '棚で答えたものも、「今日」と同じく「あなたの旅」に数えられる。';

  @override
  String purposeOf(int n, int of) {
    return '$of中$n';
  }

  @override
  String purposeSetRead(int n, int of) {
    return '$of枚中$n枚読んだ';
  }

  @override
  String purposeSetDone(int n) {
    return '$n枚すべて読んだ。棚がまた巡ってきたら、新しいカードが加わる。';
  }

  @override
  String get purposeComplete => '完了';

  @override
  String get purposeStampsFooter => 'カードを読むたびに、切手が1枚増える。';

  @override
  String get purposeSets => 'あなたのセット';

  @override
  String get purposeSetsLine => '読むだけで数に入る。答えなくてもセットは埋まる。';

  @override
  String get purposeTomorrow => '明日の棚';

  @override
  String get purposeTomorrowLine => '棚は毎日変わる。次に来るのはこれ';

  @override
  String get purposeEnd => '「探す」はここまで';

  @override
  String get purposeEndLine => 'また明日';

  @override
  String get betsRangeTitle => '範囲に賭ける';

  @override
  String get betsRangeLine => '狭いほど、当たったときにたくさんもらえる';

  @override
  String betsRangeWidth(int w, int pts) {
    return '±$w・${pts}pt';
  }

  @override
  String get betsBet => '賭ける';

  @override
  String betsInRange(int pts, String said) {
    return '範囲内：+$ptsポイント。答えは$said。';
  }

  @override
  String betsMissedRange(String said) {
    return '外れ：答えは$said。';
  }

  @override
  String get betsYourGuess => 'あなたの予想';

  @override
  String get betsAnsweredAlready => '回答済み';

  @override
  String get betsOpenCard => 'カードを開く';

  @override
  String betsWalletSays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日の残りは$nポイント',
    );
    return '$_temp0';
  }

  @override
  String get betsSlipTitle => 'あなたの賭け票';

  @override
  String betsSlipToday(String points) {
    return '今日 $points';
  }

  @override
  String get betsSlipEmpty => 'まだ賭けはありません。賭けるとここに並びます。';

  @override
  String get betsSlipTipTwice => '自信があるときは狭く。2倍もらえます。';

  @override
  String get betsSlipTipThrice => '自信があるときは狭く。3倍もらえます。';

  @override
  String betsSlipTipTimes(int times) {
    String _temp0 = intl.Intl.pluralLogic(
      times,
      locale: localeName,
      other: '自信があるときは狭く。$times倍もらえます。',
    );
    return '$_temp0';
  }

  @override
  String betsSlipNarrow(int right, int n) {
    return '狭い賭けの的中：$n回中$right回。';
  }

  @override
  String betsSlipSure(int right, int n, int pct) {
    return '$n回中$right回正解、平均の自信は$pct%。';
  }

  @override
  String get betsRight => '正解';

  @override
  String get betsWrong => '不正解';

  @override
  String betsOneIn(String n) {
    return '$n分の1';
  }

  @override
  String get betsOneInLabel => '分母';

  @override
  String betsScore(int right, int steps) {
    return '$steps回中$right回';
  }

  @override
  String betsScoreSentence(int right, int steps) {
    return '$steps回中$right回正解。';
  }

  @override
  String get betsStakeTitle => '賭けてみる';

  @override
  String betsStakeLine(int points) {
    return '1日$pointsポイント。当たれば賭けたポイントが倍に';
  }

  @override
  String get betsStakeLabel => '賭け金';

  @override
  String betsBetN(int n) {
    return '$nを賭ける';
  }

  @override
  String get betsPickFirst => 'まず1つ選んで';

  @override
  String get betsNotEnough => 'ポイント不足';

  @override
  String betsWin(int n) {
    return '$n獲得！';
  }

  @override
  String betsLose(int n) {
    return '$n失いました。';
  }

  @override
  String betsYouWereSure(int pct) {
    return '自信は$pct%でした。';
  }

  @override
  String get betsFriendTitle => '友だちと賭ける';

  @override
  String get betsFriendLine => '問題を送って、あとで予想を比べよう';

  @override
  String get betsFriendNote =>
      'あなたの予想はこの端末に残ります。カードは答えつきで届くので、先に相手の予想を聞いてください。';

  @override
  String betsFriendNoteSaid(String said) {
    return 'あなたの予想は$said。カードは答えつきで届くので、先に相手の予想を聞いてください。';
  }

  @override
  String get betsFriendSend => '友だちに送る';

  @override
  String get betsFriendCopy => '問題をコピー';

  @override
  String get betsFriendCopied => '問題をコピーしました';

  @override
  String get betsFriendAsk => 'あなたの予想は？';

  @override
  String get betsNumberTitle => 'あなたの数字';

  @override
  String get betsNumberLine => '決めて、確定して、どれだけずれたか見よう';

  @override
  String get betsLock => '確定';

  @override
  String get betsSpotOn => 'ぴったり。';

  @override
  String betsCloseEnough(String by) {
    return 'ほぼ正解：$byのずれ。';
  }

  @override
  String betsOffBy(String by) {
    return '$byのずれ。';
  }

  @override
  String get betsYou => 'あなた';

  @override
  String get betsAnswer => '答え';

  @override
  String get betsBiggerTitle => 'どっちが大きい？';

  @override
  String get betsBiggerLine => '計算で出せる2つの数字。大きいほうをタップ';

  @override
  String get betsTapIfBigger => '大きいならタップ';

  @override
  String get betsBiggerGotIt => '大きい・正解';

  @override
  String get betsBigger => '大きい';

  @override
  String get betsYourPick => 'あなたの選択';

  @override
  String get betsOr => 'または';

  @override
  String get betsBiggerFoot => 'どの数字もカードの答えです。選んだあと、タップするとそのカードが開きます。';

  @override
  String betsBiggerScore(int right, int n) {
    return '$n回中$right回正解。';
  }

  @override
  String get betsCloserTitle => 'だんだん近づく';

  @override
  String betsCloserLine(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      'other': '多いか少ないかを$steps回答えて数字に迫ろう',
    });
    return '$_temp0';
  }

  @override
  String betsCloserStart(String steps) {
    String _temp0 = intl.Intl.selectLogic(steps, {
      'other': '$stepsステップで絞り込もう。',
    });
    return '$_temp0';
  }

  @override
  String betsMoreOrLess(String v) {
    return '$vより多い？少ない？';
  }

  @override
  String betsStepOf(int at, int of) {
    return 'ステップ $at/$of';
  }

  @override
  String get betsMore => '多い';

  @override
  String get betsLess => '少ない';

  @override
  String betsCloserYesMore(String v) {
    return '正解：$vより多い。';
  }

  @override
  String betsCloserYesLess(String v) {
    return '正解：$vより少ない。';
  }

  @override
  String betsCloserNoMore(String v) {
    return '不正解：$vより多い。';
  }

  @override
  String betsCloserNoLess(String v) {
    return '不正解：$vより少ない。';
  }

  @override
  String betsCloserExact(String said) {
    return 'ちょうど$said。';
  }

  @override
  String betsCloserDone(String said, int right, int steps) {
    return '答えは$said。$steps回中$right回正解。';
  }

  @override
  String get betsMagnitudeTitle => '桁で当てる';

  @override
  String get betsMagnitudeLine => '10か、1000か、100万か？大きさを選ぼう';

  @override
  String get betsMagnitudeRight => '桁は正解。';

  @override
  String betsMagnitudeOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n桁ずれ。',
    );
    return '$_temp0';
  }

  @override
  String get betsDayTitle => '今日の賭け';

  @override
  String get betsDayLine => '予想を確定して、どれだけずれたか見よう';

  @override
  String get betsDayTag => '今日の賭け';

  @override
  String get betsDayTagSame => '今日の賭け・全員同じ問題';

  @override
  String get betsLockIn => '確定';

  @override
  String betsItIs(String said) {
    return '答えは$said。';
  }

  @override
  String betsPointsOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nポイントのずれ。',
      zero: 'ぴったり。',
    );
    return '$_temp0';
  }

  @override
  String screensQuoted(String text) {
    return '「$text」';
  }

  @override
  String get screensExpertTitle => '専門家のように考える';

  @override
  String get screensExpertLine => 'それぞれがいつも投げかける問いと、その問いが必要なカード';

  @override
  String get screensExpertStatistician => '統計学者';

  @override
  String get screensExpertStatisticianAs => '統計学者のように考える';

  @override
  String get screensExpertStatisticianAsks => '何と比べて？　全体のうちいくつ？';

  @override
  String get screensExpertEconomist => '経済学者';

  @override
  String get screensExpertEconomistAs => '経済学者のように考える';

  @override
  String get screensExpertEconomistAsks => '誰が払い、何を手放すのか？';

  @override
  String get screensExpertHistorian => '歴史家';

  @override
  String get screensExpertHistorianAs => '歴史家のように考える';

  @override
  String get screensExpertHistorianAsks => '当時の人は何を知っていたのか？';

  @override
  String get screensExpertDoctor => '医師';

  @override
  String get screensExpertDoctorAs => '医師のように考える';

  @override
  String get screensExpertDoctorAsks => 'どれくらいよくあることで、ほかに何が考えられるか？';

  @override
  String get screensExpertScientist => '科学者';

  @override
  String get screensExpertScientistAs => '科学者のように考える';

  @override
  String get screensExpertScientistAsks => '間違っていたら、どうやってわかるのか？';

  @override
  String get screensDotsTitle => '点と点をつなぐ';

  @override
  String get screensDotsLine => '分野を選んで、ほかの分野と交わるところを見よう';

  @override
  String screensDotsMeets(int subjects, int cards) {
    String _temp0 = intl.Intl.pluralLogic(
      subjects,
      locale: localeName,
      other: '$subjects分野と',
    );
    String _temp1 = intl.Intl.pluralLogic(
      cards,
      locale: localeName,
      other: '$cards枚のカードで交わる',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get screensDotsWhere => '交わるところ';

  @override
  String get screensDotsWhereLine => 'ひとつの問い、ふたつの見方';

  @override
  String get screensAskTitle => '何を理解したい？';

  @override
  String get screensAskHint => '何でも聞いてみて。単語だけでもOK';

  @override
  String get screensAskTry => 'たとえば';

  @override
  String get screensAskClear => '質問を消す';

  @override
  String screensAskFound(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n枚のカードが答えます',
    );
    return '$_temp0';
  }

  @override
  String get screensAskNone => 'それについてのカードはまだありません';

  @override
  String get screensAskNoneLine => '質問を取っておこう。答えるカードができたら、ここ、質問の下に出ます。';

  @override
  String get screensAskKeep => '質問を取っておく';

  @override
  String get screensAskKept => '保存済み';

  @override
  String get screensAskedTitle => 'あなたがした質問';

  @override
  String get screensAskedLine => 'そして、答えてくれたカード';

  @override
  String get screensAskedAnswered => '答え';

  @override
  String get screensAskedWaiting => 'まだ答えるカードはありません。できたら、ここに出ます。';

  @override
  String get screensAskedForget => 'この質問を忘れる';

  @override
  String get screensAskedForgotten => '質問を忘れました';

  @override
  String get screensWhyTitle => '「なぜ」を問い続ける';

  @override
  String get screensWhyLine => '答えるたびに、次の問いが生まれる';

  @override
  String get screensWhyAsk => 'なぜ？';

  @override
  String screensWhyBottom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '「なぜ」を$n回重ねました。',
    );
    return '$_temp0これ以上は深く行けません。';
  }

  @override
  String get screensWhyAgain => '最初から';

  @override
  String get screensWhyHoles => 'ほかの深掘りテーマ';

  @override
  String get screensWhyHolesLine => 'どれも「なぜ」を何回か重ねます';

  @override
  String screensWhyCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'なぜ$n回',
    );
    return '$_temp0';
  }

  @override
  String get screensWhyDeeper => 'さらに深く';

  @override
  String screensWhySource(String source) {
    return '出典：$source';
  }

  @override
  String screensWhyDepth(int at, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      at,
      locale: localeName,
      other: 'なぜ$of回中$at回',
    );
    return '$_temp0';
  }

  @override
  String get screensTimeTitle => '時代をめぐる';

  @override
  String get screensTimeLine => '時代をひとつずつ、今年まで。ドラッグして旅しよう';

  @override
  String get screensTimeCaption => '何年前か。目盛りひとつで10倍さかのぼります。';

  @override
  String get screensTimeNow => '今';

  @override
  String get screensTimeEarlier => 'もっと昔へ';

  @override
  String get screensTimeLater => '今に近づく';

  @override
  String get screensEraAncient => '古代の世界';

  @override
  String get screensEraAncientWhen => '500年より前';

  @override
  String get screensEraMedieval => '中世';

  @override
  String get screensEraMedievalWhen => '500年〜1500年';

  @override
  String get screensEraEarlyModern => '近世';

  @override
  String get screensEraEarlyModernWhen => '1500年〜1800年';

  @override
  String get screensEraNineteenth => '19世紀';

  @override
  String get screensEraNineteenthWhen => '1800年〜1900年';

  @override
  String get screensEraTwentieth => '前世紀';

  @override
  String get screensEraTwentiethWhen => '1900年〜2000年';

  @override
  String get screensEraRecent => '今世紀';

  @override
  String get screensEraRecentWhen => '2000年以降';

  @override
  String get screensMindTitle => '考えを変える';

  @override
  String get screensMindLine => '読む前に自分の立場を答え、読んだあとにもう一度';

  @override
  String get screensMindClaim => '主張';

  @override
  String get screensMindBefore => '読む前';

  @override
  String get screensMindTap => '自分の立場をタップ';

  @override
  String get screensMindKnow => 'わかっていること';

  @override
  String get screensMindNow => '今はどう？';

  @override
  String get screensMindAgain => 'もう一度タップ';

  @override
  String screensMindLevel(String level) {
    String _temp0 = intl.Intl.selectLogic(level, {
      '0': 'まったくそう思わない',
      '1': 'そう思わない',
      '2': 'わからない',
      '3': 'そう思う',
      'other': 'とてもそう思う',
    });
    return '$_temp0';
  }

  @override
  String screensMindToward(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '根拠のほうへ$n段階近づきました。',
    );
    return '$_temp0';
  }

  @override
  String get screensMindSame => '前と同じ。カード1枚は、あくまで1枚。';

  @override
  String get screensMindAlready => '読む前から、根拠と同じ考えでした。';

  @override
  String get screensMindAway => '根拠から離れました。もう一度読む価値ありです。';

  @override
  String get screensMindFirst => 'まずは自分の立場を。読む前に、ワンタップで。';

  @override
  String screensMindChanged(int changed, int total) {
    return '$total件中$changed件で考えが変わりました。';
  }

  @override
  String get screensMindFoot => '考えが変わったなら、カードが役目を果たした証拠です。';

  @override
  String get screensSayTitle => '今夜、話そう';

  @override
  String get screensSayLine => '夕食で話すひとこと。話したらタップ';

  @override
  String get screensSayTonight => '今夜のひとこと';

  @override
  String get screensSaySaid => '話した！';

  @override
  String get screensSayDone => 'もう話した';

  @override
  String screensSayWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今週は$n回話しました。',
      zero: '今週はまだ話していません。',
    );
    return '$_temp0';
  }

  @override
  String get screensSayCounts => '話したひとことは、今週のトップにもカウントされます。';

  @override
  String get screensFrontName => 'The Astute';

  @override
  String get screensFrontEdition => '今日の号';

  @override
  String get screensFrontSame => 'みんな同じ';

  @override
  String get screensFrontLead => 'トップ記事';

  @override
  String get screensFrontNumbers => '数字で見る';

  @override
  String get screensFrontCorrections => '訂正';

  @override
  String get screensFrontPuzzle => '今日のパズル';

  @override
  String get screensFrontEnd => '今日の号はここまで';

  @override
  String get screensFrontTomorrow => '明日の号は朝に届きます';

  @override
  String exploreDayRead(int read, int of) {
    return '今日：$of枚中$read枚読了';
  }

  @override
  String exploreDayLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '残り$n枚',
    );
    return '$_temp0';
  }

  @override
  String get exploreDayDone => 'すべて読了';

  @override
  String get exploreDayOpen => '今日のカードへ';

  @override
  String get exploreGameNone => '今は遊べるものがありません。また明日。';

  @override
  String get challengesTitle => 'チャレンジ';

  @override
  String get challengesLine => '判断と見積もりの短い練習。どれも数分で終わります。';

  @override
  String challengesPage(int n, int of) {
    return '$ofページ中$nページ目';
  }

  @override
  String get gamePlay => '始める';

  @override
  String get sixtyRules =>
      '8つの主張を、1分で正しいか間違いか判断します。急いで判断する力を測ります。私たちが読むものの大半は、そうして判断されています。';

  @override
  String get sixtyReview => '8つの主張';

  @override
  String get gameRight => '正解';

  @override
  String get gameWrong => '不正解';

  @override
  String get gameUnanswered => '未回答';

  @override
  String get gameNext => '次のチャレンジ';

  @override
  String sixtyShareHead(String date) {
    return 'Astute · 60秒 · $date';
  }

  @override
  String sixtyShareScore(int n, int of, int s) {
    return '$of問中$n問正解 · $s秒';
  }

  @override
  String sixtySecondsLeftLabel(int s) {
    String _temp0 = intl.Intl.pluralLogic(
      s,
      locale: localeName,
      other: '残り$s秒',
    );
    return '$_temp0';
  }

  @override
  String get gameReview => 'カード';

  @override
  String get gameTomorrow => '次のラウンドは明日';

  @override
  String get gameContinue => '続ける';

  @override
  String gameShareHead(String game, String date) {
    return 'Astute · $game · $date';
  }

  @override
  String gameShareScore(int n, int of) {
    return '$of問中$n問正解';
  }

  @override
  String gameCardsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日は$n枚',
    );
    return '$_temp0';
  }

  @override
  String get gameAllRight => '全問正解。';

  @override
  String gamePoints(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nポイント',
    );
    return '$_temp0';
  }

  @override
  String get gameSeeResult => '結果を見る';

  @override
  String get gameNextCard => '次へ';

  @override
  String get spotOnce => '選べるのは1日1回';

  @override
  String get spotGotIt => '間違いを見抜いた。';

  @override
  String get spotMissedIt => 'それではない。それは正しい。';

  @override
  String get tfRules =>
      'たいていの人が間違える主張です。正しいか間違いかを答え、理由を読みましょう。判断力を測ります。本当に正しいことと、ただ当たり前に見えることを見分ける力です。';

  @override
  String get inOrderTitle => '時代順';

  @override
  String get inOrderRules =>
      'カードから4つの出来事。年は伏せてあります。起きた順に並べてください。時系列の感覚を測ります。原因は結果より先に起こる、あらゆる説明の最初の試金石です。';

  @override
  String get inOrderFirst => '最初に起きた出来事をタップ。';

  @override
  String get inOrderNext => '次に起きたものをタップ。';

  @override
  String get inOrderReady => '全部並べました。';

  @override
  String get inOrderCheck => '順番を確認';

  @override
  String inOrderPlaced(int n) {
    return '$n番目';
  }

  @override
  String inOrderYours(int n) {
    return 'あなたの順番：$n';
  }

  @override
  String get inOrderPerfect => 'すべて正しい順番。';

  @override
  String get timeGap => '伏せられた年';

  @override
  String get whatYearTitle => '何年？';

  @override
  String get whatYearRules =>
      '年が伏せられた3つの出来事。それぞれの年をダイヤルで合わせます。近いほど高得点で、最高10ポイント。出来事がいつ起きたかの感覚を測ります。';

  @override
  String whatYearPoints(int n, int of) {
    return '$of点中$n点';
  }

  @override
  String get whatYearPerfect => 'すべての年がぴったり。';

  @override
  String whatYearOffInAll(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '合計$n年のずれ。',
    );
    return '$_temp0';
  }

  @override
  String whatYearSaid(String guess, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: 'あなたの答え：$guess・$pointsポイント',
    );
    return '$_temp0';
  }

  @override
  String whatYearOff(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n年のずれ',
    );
    return '$_temp0';
  }

  @override
  String whatYearEarlier(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n年前へ',
    );
    return '$_temp0';
  }

  @override
  String whatYearLater(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n年後へ',
    );
    return '$_temp0';
  }

  @override
  String get whatYearDial => '年';

  @override
  String get beforeAfterTitle => '前か後か？';

  @override
  String get beforeAfterRules =>
      '6つの出来事が順に出てきます。それぞれ上の出来事より前か後かを答えてください。順序の感覚を測ります。';

  @override
  String get beforeAfterBefore => '前';

  @override
  String get beforeAfterAfter => '後';

  @override
  String beforeAfterAsk(String year) {
    return '$year年より前？後？';
  }

  @override
  String beforeAfterSaidBefore(String year) {
    return 'あなたの答え：$year年より前';
  }

  @override
  String beforeAfterSaidAfter(String year) {
    return 'あなたの答え：$year年より後';
  }

  @override
  String get beforeAfterStart => 'ここから始まり';

  @override
  String get beforeAfterPerfect => 'ひとつも外さなかった。';

  @override
  String biggerPairsToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日は$n組',
    );
    return '$_temp0';
  }

  @override
  String get sixtySkill => '直感';

  @override
  String get spotSkill => '見極め';

  @override
  String get tfSkill => '判断';

  @override
  String get biggerSkill => '比較';

  @override
  String get closerSkill => '見積もり';

  @override
  String get magnitudeSkill => '桁感覚';

  @override
  String get rangeSkill => '較正';

  @override
  String get stakeSkill => '確信';

  @override
  String get numberSkill => '精度';

  @override
  String get inOrderSkill => '時系列';

  @override
  String get whatYearSkill => '年代推定';

  @override
  String get beforeAfterSkill => '前後関係';

  @override
  String get sixtyAsks => '1分間で8つの主張。';

  @override
  String get spotAsks => '4つの主張、1つだけが誤り。';

  @override
  String get tfAsks => '多くの人が間違える主張。';

  @override
  String get biggerAsks => '2つの数字。大きいのはどちら？';

  @override
  String get closerAsks => '一歩ずつ、数字に近づく。';

  @override
  String get magnitudeAsks => '正しい10の累乗を見つける。';

  @override
  String get rangeAsks => 'ちょうどよい幅の範囲を。';

  @override
  String get stakeAsks => '確信の度合いに応じて賭ける。';

  @override
  String get numberAsks => 'ひとつの数字に決める。';

  @override
  String get inOrderAsks => '4つの出来事を古い順に。';

  @override
  String get whatYearAsks => '出来事を、その年に置く。';

  @override
  String get beforeAfterAsks => '直前の出来事と比べて前か後か。';

  @override
  String get challengeBest => '自己ベスト';

  @override
  String get challengeToday => '今日';

  @override
  String get challengeAccuracy => '正答率';

  @override
  String get challengeTime => '時間';

  @override
  String challengeSeconds(int s) {
    return '$s秒';
  }

  @override
  String get challengePersonalBest => '自己ベスト';

  @override
  String challengeAboveChance(int n, int of) {
    return '偶然を上回る結果です。当てずっぽうなら平均で$of中$n。';
  }

  @override
  String challengeAtChance(int n, int of) {
    return '偶然と同じ水準です。当てずっぽうなら平均で$of中$n。';
  }

  @override
  String challengeBelowChance(int n, int of) {
    return '偶然を下回る結果です。当てずっぽうなら平均で$of中$n。';
  }

  @override
  String sixtyUnanswered(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '時間切れで、$nつの主張が未回答のままです。',
    );
    return '$_temp0';
  }

  @override
  String get challengeAgain => 'もう一度';

  @override
  String get spotRules =>
      '4つの主張のうち、3つは正しく、1つは間違いです。間違いを見つけてください。根拠のある主張と、もっともらしく聞こえるだけの主張を見分ける力を測ります。';

  @override
  String get spotAsk => '間違いだと思う主張をタップしてください。';

  @override
  String get biggerRules =>
      '2つの数字は、それぞれカードの問いの答えです。大きいと思うほうをタップしてください。比率の感覚を測ります。';

  @override
  String get biggerAsk => '答えが大きいほうのカードをタップしてください。';

  @override
  String biggerRight(String big, String small) {
    return '正解：$bigは$smallより大きい。';
  }

  @override
  String biggerWrong(String big, String small) {
    return '不正解：$bigは$smallより大きい。';
  }

  @override
  String get closerRules =>
      'ある割合に一歩ずつ近づきます。毎回、残った範囲の真ん中より多いか少ないかを答えてください。見積もる力を測ります。';

  @override
  String closerDoneSteps(String said, int right, int steps) {
    return '答えは$said。$stepsステップ中$right回正解。';
  }

  @override
  String closerExactSteps(String said, int right, int steps) {
    return '答えはちょうど$said。$stepsステップ中$right回正解。';
  }

  @override
  String closerStepsRight(int right, int steps) {
    return '$stepsステップ中$right回正解。';
  }

  @override
  String get magnitudeRules =>
      '10か、1000か、100万か。答えにいちばん近い10の累乗を選んでください。規模の感覚を測ります。正確な数字より大切な感覚です。';

  @override
  String get rangeRules =>
      '予想を決め、その周りに範囲を設定します。範囲が狭いほど、答えが入ったときの得点が高くなります。較正を測ります。自分がどれだけ知っているかを知る力です。';

  @override
  String rangeOption(int w, int pts) {
    return '±$w・$ptsポイント';
  }

  @override
  String rangeIn(String said, int pts) {
    String _temp0 = intl.Intl.pluralLogic(
      pts,
      locale: localeName,
      other: '答えは$said。範囲内なので+$ptsポイント。',
    );
    return '$_temp0';
  }

  @override
  String rangeOut(String said) {
    return '答えは$said。範囲外です。';
  }

  @override
  String stakeRules(int points) {
    return '答えを選び、1日$pointsポイントの中からポイントを賭けます。正解なら賭け金は倍に、不正解なら失います。確信の強さを測ります。知っていることに、知っていることだけに賭ける力です。';
  }

  @override
  String stakeWon(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '正解：$nポイント獲得。',
    );
    return '$_temp0';
  }

  @override
  String stakeLost(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '不正解：$nポイントを失いました。',
    );
    return '$_temp0';
  }

  @override
  String get numberRules =>
      'ボタンで数字を1つ決め、確定します。精度を測ります。1つの数字に決めなければならないとき、どこまで近づけるかです。';

  @override
  String tfRightIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': '正解：正しい主張です。',
      'other': '正解：間違った主張です。',
    });
    return '$_temp0';
  }

  @override
  String tfWrongIs(String side) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'true': '不正解：正しい主張です。',
      'other': '不正解：間違った主張です。',
    });
    return '$_temp0';
  }

  @override
  String inOrderTold(int n, int of) {
    return '$of個中$n個が正しい位置。';
  }

  @override
  String get whatYearYours => 'あなたの年';

  @override
  String get whatYearExactly => 'ぴったりの年';

  @override
  String beforeAfterRight(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': '正解：$year年、$above年より前。',
      'other': '正解：$year年、$above年より後。',
    });
    return '$_temp0';
  }

  @override
  String beforeAfterWrong(String side, String year, String above) {
    String _temp0 = intl.Intl.selectLogic(side, {
      'before': '不正解：$year年、$above年より前。',
      'other': '不正解：$year年、$above年より後。',
    });
    return '$_temp0';
  }

  @override
  String get challengeAnswer => '答え';

  @override
  String get challengeYouSaid => 'あなたの答え';

  @override
  String get challengePoints => 'ポイント';

  @override
  String get challengeThisRound => 'このラウンド';

  @override
  String get challengeLeftToday => '今日の残り';

  @override
  String exploreSubjectLevel(String subject, int n) {
    return '$subject、レベル$n';
  }

  @override
  String exploreBecauseSaved(String question) {
    return '「$question」を保存したから';
  }

  @override
  String get todaySeeAgain => 'もう一度見る';

  @override
  String get todaySeeAgainHint => '今日のカードをもう一度、全画面で最初から';

  @override
  String get yourFiveFromToday => '今日のあなたの5枚';

  @override
  String get dayMomentTitle => '今日の5枚、完了。';

  @override
  String get dayMomentLater => 'あとで';

  @override
  String get yourDayCard => 'あなたの今日';

  @override
  String get tuneTitle => 'ミックスを調整';

  @override
  String get tuneEntryLine => '各分野をどれくらい、そしてどの部分を';

  @override
  String get tuneLearned => '気に入ったカードと捨てたカードで、すでに調整されています。スライドで変更できます。';

  @override
  String get tuneFresh => '分野をスライドして、表示する量を調整できます。';

  @override
  String get tuneHowMuch => 'それぞれの量';

  @override
  String get tuneInsideLine => '気に入った部分ほど先に並びます。タップで外し、長押しで中身を見られます。';

  @override
  String get tuneSave => '保存';

  @override
  String get tuneHoldHint => 'ジャンルを長押しすると、中の小さなテーマが開きます';

  @override
  String get shareDayTitle => '今日をシェア';

  @override
  String get shareDayRead => '5枚、読了';

  @override
  String get shareDayTurn => '1日5枚。次はあなたの番。';

  @override
  String shareDaySure(int n) {
    return '確信度$n%';
  }

  @override
  String get shareDayHeadline => '今日の5枚';

  @override
  String get shareFormatCover => '表紙';

  @override
  String get shareFormatList => 'リスト';

  @override
  String get shareFormatStory => 'ストーリー';

  @override
  String crowdGotRight(int n) {
    return '正解した読者は$n%';
  }

  @override
  String crowdGotWrong(int n) {
    return '読者の$n%も間違えました';
  }

  @override
  String get challengeFriend => '友だちに挑戦状';

  @override
  String get challengeLine => 'これ、わかる？';

  @override
  String pathFree(int n) {
    return '$n枚無料';
  }

  @override
  String pathMoreTitle(int n) {
    return 'このコースにはあと$n枚。';
  }

  @override
  String get pathMoreLine => 'すべてのコースを最後まで。やさしいカードから難しいカードへ、毎週新しいコースも。';

  @override
  String get pathMoreGo => 'コースを最後まで読む';

  @override
  String get paywallPathsTitle => 'すべてのコースを、最後まで。';

  @override
  String get paywallPathsMark => '最後まで。';

  @override
  String get paywallPathsLine => '最初のコースはまるごと無料。Astute+ならすべて。';

  @override
  String get widgetAskTitle => '明日の最初のカードを、ホーム画面に。';

  @override
  String get widgetAskLine => 'アプリを開かなくても毎朝新しいカード。連続日数もそのそばに。';

  @override
  String get widgetAskStepHold => 'ホーム画面の何もないところを長押しします。';

  @override
  String get widgetAskStepAppleAdd => '「編集」、「ウィジェットを追加」の順にタップします。';

  @override
  String get widgetAskStepApplePick => 'Astuteを探してサイズを選び、「ウィジェットを追加」をタップします。';

  @override
  String get widgetAskStepAndroidAdd => '「ウィジェット」をタップします。';

  @override
  String get widgetAskStepAndroidPick =>
      'Astuteを探し、ウィジェットを長押しして置きたい場所へドラッグします。';

  @override
  String get widgetAskLockScreen => 'ロック画面にも置けます。ロック画面を長押しして「カスタマイズ」をタップします。';

  @override
  String get widgetAskPin => 'ホーム画面に追加';

  @override
  String get widgetAskGotIt => 'わかりました';

  @override
  String get widgetAskNotNow => '今はしない';

  @override
  String pathCardOf(int n, int total) {
    return '$total枚中$n枚目';
  }

  @override
  String get pathDoorNext => 'コースの次へ';

  @override
  String get shareSendCard => 'カードを送る';

  @override
  String get shareAsImage => '画像で';

  @override
  String get shareCopyLink => 'リンクをコピー';

  @override
  String get shareTargetMessages => 'メッセージ';

  @override
  String get shareCopied => 'コピーしました';

  @override
  String get shareAnswerNote => '友だちにはまず問いが届きます。答えはカードのページで、ワンタップ先に。';

  @override
  String get shareWhichSide => 'あなたはどっち派？';

  @override
  String get rereadRight => '最初は正解でした。';

  @override
  String get rereadWrong => '最初は不正解でした。';

  @override
  String betsDayShareLine(int off) {
    String _temp0 = intl.Intl.pluralLogic(
      off,
      locale: localeName,
      other: '$offポイント差',
      zero: 'ぴったり正解',
    );
    return 'Astuteの今日の賭け：$_temp0。もっと近づける？';
  }

  @override
  String get playTheCard => 'カードで遊ぶ';

  @override
  String get openTheCard => 'カードを開く';

  @override
  String get perkPathsTitle => 'すべてのコースを最後まで';

  @override
  String get perkPathsLine => '最初のコースはまるごと無料。Astute+ならすべて。';

  @override
  String get journeyStrongest => '得意';

  @override
  String get journeyMostMissed => '苦手';

  @override
  String journeyRightShare(String pct) {
    return '正解率 $pct';
  }

  @override
  String get journeyChangedMind => '考えが変わった';

  @override
  String get journeyNewToYou => '初めて知った';

  @override
  String journeyReactedOf(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'たずねた$n枚のうち',
    );
    return '$_temp0';
  }

  @override
  String journeyKnewAlready(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n枚は知っていた',
    );
    return '$_temp0';
  }

  @override
  String get storyLabTitle => 'あなたの旅、ひとつの物語として';

  @override
  String get storyLabNote => '新バージョン · 試験中、TestFlight のみ';

  @override
  String get storyChapterWeek => '今週';

  @override
  String get storyChapterWhere => 'いまの位置';

  @override
  String get storyChapterReason => '考え方';

  @override
  String get storyChapterPractice => '練習';

  @override
  String get storyChapterStory => 'あなたの物語';

  @override
  String get journeyChapterKnow => '知っていること';

  @override
  String get journeyChapterHabits => 'あなたの習慣';

  @override
  String get journeyChapterCoach => 'あなたについてのメモ';

  @override
  String get coachTeaser =>
      '今週のあなたの考え方を、頼めばAIが書きます。うまくいったこと、気をつけたい落とし穴、次に試すこと。';

  @override
  String get coachRead => '今週のメモを読む';

  @override
  String storyHeadlineSure(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '自信を持って答えたとき、10回中$n回正解でした。',
    );
    return '$_temp0';
  }

  @override
  String get storyBetter => '先週より良くなりました。';

  @override
  String get storyWorse => '先週より少し下がりました。';

  @override
  String storyHeadlineStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日連続。この流れを続けよう。',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineStrong(String subject, String pct) {
    return '$subjectでは$pctの確率で正解しています。';
  }

  @override
  String storyHeadlineRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n枚のカードを読みました。ここから始まります。',
      zero: '最初のカードが待っています。',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadWeek(int n, int week) {
    String _temp0 = intl.Intl.pluralLogic(
      week,
      locale: localeName,
      other: 'これまでに$n枚、今週は$week枚読みました。',
      zero: 'これまでに$n枚読みました。今週はまだです。',
    );
    return '$_temp0';
  }

  @override
  String storyHeadlineReadAllWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n枚読みました。すべて今週です。',
      one: 'これまでに1枚読みました。',
    );
    return '$_temp0';
  }

  @override
  String storySaidRight(String sure, String right) {
    return '自信は$sure、正解率は$rightです。';
  }

  @override
  String storySaidRightToGo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '自信の度合いを添えた回答があと$n件で測定できます。',
    );
    return '$_temp0';
  }

  @override
  String storyOverconfident(String subject, int points) {
    return '自信過剰な分野：$subject（$pointsポイント）';
  }

  @override
  String get storyUnlock => 'Astute+ で見る';

  @override
  String storyPracticeMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '自信があったのに間違えた$n枚',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeChanged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '考えが変わった$n枚',
    );
    return '$_temp0';
  }

  @override
  String storyPracticeBlind(String subject) {
    return '$subjectの新しいカード5枚';
  }

  @override
  String get storyPracticeNone => 'まだ練習するものはありません。いくつかカードに答えると出てきます。';

  @override
  String get storyFirstCard => '最初のカード';

  @override
  String storyReached(String level) {
    return '到達：$level';
  }

  @override
  String storyBestStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '最高記録：$n日',
    );
    return '$_temp0';
  }

  @override
  String storyCardsRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n枚読了',
    );
    return '$_temp0';
  }

  @override
  String get storyToday => '今日';

  @override
  String get storySeePath => '道のりを見る';

  @override
  String exploreFreshCards(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '上に新しいカードが$n枚',
    );
    return '$_temp0';
  }

  @override
  String get exploreUpToDate => 'すべて見ました。今は新しいものはありません。';

  @override
  String get deeperTitle => 'もっと深く';

  @override
  String get deeperSimple => 'やさしく説明して';

  @override
  String get deeperWhy => 'なぜ大事か';

  @override
  String get deeperSides => '両方の立場';

  @override
  String get deeperExample => '日常の例';

  @override
  String get deeperQuiz => '新しい場面で試してみる';

  @override
  String get deeperQuizRight => '正解。';

  @override
  String get deeperQuizWrong => '惜しい。';

  @override
  String get mathsDailySolve => '解いてみる';

  @override
  String get mathsDailySolved => '正解';

  @override
  String get mathsDailyMissed => '今回は残念';

  @override
  String get mathsDailyTomorrow => '明日また新しい問題';

  @override
  String get mathsDailyAnother => '似た問題をもう一問';

  @override
  String goalShelf(String goal) {
    return '役立つ場面：$goal';
  }

  @override
  String get goalDecide => '日々の決断';

  @override
  String get goalPeople => '人づきあい';

  @override
  String get goalBusiness => '仕事とビジネス';

  @override
  String get goalMoney => 'お金と買い物';

  @override
  String get goalHealth => '健康';

  @override
  String get goalDecideLine => '選択、リスク、確率を、勘に頼らずに。';

  @override
  String get goalNews => 'ニュースとSNS';

  @override
  String get goalNewsLine => '見出し、統計、投稿：本当に信じていいもの。';

  @override
  String get goalPeopleLine => '誰があなたを説得しようとしているか、そして伝わる話し方。';

  @override
  String get goalBusinessLine => '交渉、インセンティブ、アイデアの裏にある数字。';

  @override
  String get goalMoneyLine => '価格、セール、金利：取引のわな。';

  @override
  String get goalHealthLine => 'ダイエット、治療、研究：根拠が示すこと。';

  @override
  String mathsDailyStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日連続',
    );
    return '$_temp0';
  }

  @override
  String get deeperYourTake => 'あなたの考えを分析';

  @override
  String get deeperYourTakeHint => 'どう思うか書いてください…';

  @override
  String get deeperAnalyse => '分析する';

  @override
  String get deeperAsk => 'このカードについて質問';

  @override
  String get deeperAskHint => '質問を入力…';

  @override
  String get deeperSend => '質問する';

  @override
  String get deeperSource => '出典';

  @override
  String get deeperOpenSource => '原文を開く';

  @override
  String get deeperAiNote => 'AIが答えます。間違えることもあります。';

  @override
  String get deeperBusy => '考えています…';

  @override
  String get deeperTomorrow => '今日はここまで。また明日。';

  @override
  String get deeperTryAgain => '届きませんでした。少ししてからもう一度。';

  @override
  String get deeperUnavailable => '今はご利用いただけません。後でもう一度お試しください。';

  @override
  String get deeperPaused => '今日の回答は一時停止中です。明日また再開します。';

  @override
  String newsOutlets(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n媒体');
    return '$_temp0';
  }

  @override
  String newsHoursAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n時間前',
      zero: 'たった今',
    );
    return '$_temp0';
  }

  @override
  String newsDaysAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日前',
      one: '昨日',
    );
    return '$_temp0';
  }

  @override
  String get newsWorld => '国際';

  @override
  String get newsKeyPoints => '要点';

  @override
  String get newsBehind => 'ニュースの背景';

  @override
  String get newsMeansForYou => 'あなたにとっての意味';

  @override
  String get newsMeans => 'その意味';

  @override
  String get newsHappenedBefore => '前にもあった';

  @override
  String get newsSources => '情報源';

  @override
  String get newsMadeFrom => 'Astuteがこれらの記事をもとに書き、記事と照らし合わせて確かめました。';

  @override
  String get newsWhyItMatters => 'なぜ重要か';

  @override
  String get deeperDeclined => 'これには答えられません。';

  @override
  String get deeperPlusOnly => 'Astute+ で';

  @override
  String get deeperSimpleLead => 'このカードの考えを、好奇心いっぱいの10歳に話すように。';

  @override
  String get deeperSidesLead => 'それぞれの立場のいちばん強い言い分と、決め手になるもの。';

  @override
  String get deeperExampleLead => 'ふつうの一日の中で、この考えが顔を出す瞬間。';

  @override
  String get deeperQuizLead => 'カードにない場面で、問題がひとつ、答えが三つ。';

  @override
  String get deeperYourTakeLead => 'あなたの考えの筋が通っているところ、つまずくところ、そして確かめるための質問。';

  @override
  String get deeperAskLead => 'このカードで気になったことを、なんでも。';

  @override
  String get deeperSideA => '一方の立場';

  @override
  String get deeperSideB => 'もう一方の立場';

  @override
  String get deeperVersus => 'VS';

  @override
  String get deeperRetry => 'もう一度';

  @override
  String get deeperSimpleGo => '説明して';

  @override
  String get deeperSidesGo => '両方の立場を見せて';

  @override
  String get deeperExampleGo => '例を出して';

  @override
  String get deeperQuizGo => '試してみる';

  @override
  String get bookOfTheWeek => '今週の本';

  @override
  String bookIdeas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nつのアイデア',
    );
    return '$_temp0';
  }

  @override
  String bookMoreTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'この本のアイデアはあと$nつ',
    );
    return '$_temp0';
  }

  @override
  String get bookMoreLine => '本はすべて Astute+ で。無料の本は毎週入れ替わります。';

  @override
  String get bookMoreGo => '本をすべて読む';

  @override
  String bookMinutes(int n) {
    return '$n分';
  }

  @override
  String get bookStart => '読み始める';

  @override
  String get bookContinue => '続きを読む';

  @override
  String get bookAgain => 'もう一度読む';

  @override
  String get bookTheIdeas => 'アイデア';

  @override
  String get bookRecommendedBy => 'この本をすすめた人';

  @override
  String get bookFreeThisWeek => '今週は無料';

  @override
  String get booksSeeAll => 'すべて見る';

  @override
  String get booksLibraryTitle => 'すべての本';

  @override
  String get bookDoneTitle => '読了';

  @override
  String bookDoneLine(int ideas, int minutes) {
    return '$ideasつの大事なアイデアを$minutes分で。';
  }

  @override
  String bookDoneCount(int count) {
    return '読み終えた本：$count冊';
  }

  @override
  String get bookDoneNext => '次の本';

  @override
  String get bookDoneGo => '開く';

  @override
  String bookRetold(String title, String author) {
    return '$author『$title』のアイデアを、Astute の言葉で紹介しています。本の全文は書店でどうぞ。';
  }

  @override
  String get foundersTitle => '創業者が読む本';

  @override
  String founderBookCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n冊');
    return '$_temp0';
  }

  @override
  String get founderTheirBooks => 'すすめた本';

  @override
  String founderRole(String id, String role) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'bill_gates': 'マイクロソフトの共同創業者',
      'warren_buffett': 'バークシャー・ハサウェイを築いた投資家',
      'mark_zuckerberg': 'Facebookの創業者',
      'charlie_munger': 'バークシャー・ハサウェイでのウォーレン・バフェットのパートナー',
      'marc_andreessen': 'ネットスケープとアンドリーセン・ホロウィッツの共同創業者',
      'tobi_lutke': 'Shopifyの創業者',
      'naval_ravikant': 'AngelListの共同創業者',
      'other': '$role',
    });
    return '$_temp0';
  }

  @override
  String founderWhere(String id, String where) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'gates_summer': 'GatesNotes、夏の読書リスト',
      'berkshire_meeting': 'バークシャー・ハサウェイの年次株主総会',
      'berkshire_letter': 'バークシャー・ハサウェイの株主への手紙',
      'year_of_books': 'Facebookの「A Year of Books」',
      'publisher_praise': '出版社に寄せた推薦の言葉',
      'ferriss_five': 'The Tim Ferriss Show、これまで読んだ最高の5冊のひとつとして',
      'other': '$where',
    });
    return '$_temp0';
  }

  @override
  String founderAbout(String name) {
    return 'これらは$nameが公の場ですすめた本で、引用した言葉と語られた場所を添えています。$nameは Astute とは関係ありません。';
  }

  @override
  String founderPhoto(String author, String licence) {
    return '写真：$author、$licence、Wikimedia Commons、トリミング';
  }

  @override
  String founderAlso(String names) {
    return 'ほかにすすめた人：$names';
  }

  @override
  String get firstCardTitle => '最初のカード';

  @override
  String get firstCardSwipeOn => 'スワイプで先へ';

  @override
  String get trialOfferTitle => 'Astute+のすべてを試す。';

  @override
  String get trialOfferMark => 'Astute+';

  @override
  String get trialOfferLine => 'どちらを選んでも、今日の5枚が待っています。';

  @override
  String get trialStepToday => '今日';

  @override
  String get trialStepTodayLine => 'Astute+のすべてが使えます。お支払いはありません。';

  @override
  String trialStepDay(int day) {
    return '$day日目';
  }

  @override
  String trialStepReminderLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '通知でお知らせします：残り$days日。',
    );
    return '$_temp0';
  }

  @override
  String get trialStepChargeLine => '毎年自動で更新されます。24時間前までにキャンセルすれば、料金はかかりません。';

  @override
  String get trialOfferStart => '無料トライアルを始める';

  @override
  String get trialOfferFree => '無料で続ける';

  @override
  String get paywallStepFree => 'すべて無料';

  @override
  String get paywallStepRemind => 'お知らせします';

  @override
  String get paywallChargedToday => '本日請求 · いつでもキャンセル可能';

  @override
  String paywallGoalTitle(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': 'もっと良い決断をしたい人へ。',
      'money': 'お金でだまされたくない人へ。',
      'people': '人を理解したい人へ。',
      'news': '見出しにだまされない人へ。',
      'health': '健康について根拠を求める人へ。',
      'business': '仕事で物事をはっきり見たい人へ。',
      'other': '物事をはっきり見たい人へ。',
    });
    return '$_temp0';
  }

  @override
  String paywallGoalMark(String goal) {
    String _temp0 = intl.Intl.selectLogic(goal, {
      'decide': '良い決断',
      'money': 'お金',
      'people': '人を理解',
      'news': '見出し',
      'health': '根拠',
      'business': 'はっきり',
      'other': 'はっきり',
    });
    return '$_temp0';
  }

  @override
  String paywallMadeLine(String subjects) {
    return '$subjectsから、あなたのレベルで毎日5枚。間違えたカードは、身につくまで戻ってきます。そして、週ごとに自分の変化が見えます。';
  }

  @override
  String subjectsTwo(String a, String b) {
    return '$aと$b';
  }

  @override
  String subjectsThree(String a, String b, String c) {
    return '$a、$b、$c';
  }

  @override
  String get firstWeekTitle => '最初の1週間';

  @override
  String get firstMonthTitle => '最初の1か月';

  @override
  String firstOfferDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日間の読書',
    );
    return '$_temp0';
  }

  @override
  String get firstWeekBest => 'この1週間のベストカード';

  @override
  String get firstMonthBest => 'この1か月のベストカード';

  @override
  String firstOfferBestWhy(String why) {
    String _temp0 = intl.Intl.selectLogic(why, {
      'said': '誰かに話したカードです。',
      'liked': '気に入ったカードです。',
      'saved': '保存したカードです。',
      'changed': '考えが変わったカードです。',
      'right': '正解したカードです。',
      'other': '手元に残したカードです。',
    });
    return '$_temp0';
  }

  @override
  String firstOfferTrialTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+を$days日間無料で',
    );
    return '$_temp0';
  }

  @override
  String get firstOfferPlusLine => '毎日の5枚すべてをあなたのために。すべてのコースと、15分で読める本も。';

  @override
  String get firstOfferNotNow => '今はしない';

  @override
  String get listenEntry => '今日の5枚を聴く';

  @override
  String get listenEntryShort => '聴く';

  @override
  String get listenTitle => '今日の5枚';

  @override
  String get listenQuestion => '問い';

  @override
  String get listenThink => '考えてみて…';

  @override
  String get listenAnswer => '答え';

  @override
  String get listenPreparing => '音声を準備しています…';

  @override
  String get listenWaiting => '次のカードを準備中…';

  @override
  String get listenFreeNote => '最初の1枚は無料。残りはAstute+で。';

  @override
  String get listenOfferTitle => '今日の残りのカードを、読み上げで';

  @override
  String get listenOfferLine => 'Astute+なら毎日5枚すべてを、画面をロックしたままでも聴けます。';

  @override
  String get listenNothing => 'このカードには聴ける内容がありません';

  @override
  String get listenCardUnavailable => '今は利用できません';

  @override
  String get listenUnavailable => '今は聴くことができません。後でもう一度お試しください。';

  @override
  String get listenTomorrow => '今日聴けるのはここまで。また明日。';

  @override
  String get listenDone => '今日のカードをすべて聴きました。';

  @override
  String get listenAgain => 'もう一度聴く';

  @override
  String get listenNextCard => '次のカード';

  @override
  String summaryReadIn(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes分で読む',
    );
    return '$_temp0';
  }

  @override
  String get summaryContinue => '続きを読む';

  @override
  String get summaryAgain => 'もう一度読む';

  @override
  String summaryPartOf(int part, int of) {
    return 'パート$part／$of';
  }

  @override
  String summaryMinutesLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '残り$n分',
    );
    return '$_temp0';
  }

  @override
  String summaryListenFor(int minutes) {
    return '聴く · $minutes分';
  }

  @override
  String get summaryPause => '一時停止';

  @override
  String get summaryResume => '続きを聴く';

  @override
  String get summaryFreeNote => '最初のパートは無料、残りはAstute+で。';

  @override
  String get summaryTitle => '要約';

  @override
  String get summaryNowPlaying => '再生中';

  @override
  String get summaryNextPart => '次のパート';

  @override
  String get summaryFinish => '読み終える';

  @override
  String get summaryContents => '目次';

  @override
  String summaryDoneTitle(String title) {
    return '$titleを読み終えました';
  }

  @override
  String get summaryDoneLine => 'この本のカードで、アイデアを記憶に残しましょう。';

  @override
  String get summaryToCards => 'アイデアをカードで';

  @override
  String get summaryBackToBook => '本に戻る';

  @override
  String get summaryGateTitle => 'この要約の続きはAstute+で';

  @override
  String summaryGateLine(int parts) {
    return 'どの本も全$partsパートを読んで聴けます。今週の本は誰でも無料です。';
  }

  @override
  String get summaryNeedsNetwork => 'この要約は一度だけインターネット接続が必要です。';

  @override
  String get bookAudioBack => '15秒戻る';

  @override
  String get bookAudioWaiting => '次のパートを準備しています…';

  @override
  String get bookAudioDone => '最後まで聴きました。';

  @override
  String get bookAudioOfferTitle => 'この本の続きを聴く';

  @override
  String get bookAudioOfferLine => 'Astute+なら、どの要約も最後まで読み上げます。画面ロック中も。';

  @override
  String get bookAudioStop => '再生を停止';

  @override
  String get bookAudioOpen => 'プレーヤーを開く';

  @override
  String get inviteSection => '友だち';

  @override
  String get inviteRow => '友だちを招待';

  @override
  String get inviteRowLine => 'ふたりともAstute+が1週間';

  @override
  String get inviteCodeRow => 'コードをお持ちですか？';

  @override
  String get inviteCodeAccepted => 'コードを受け付けました';

  @override
  String get inviteCodeAcceptedLine => '最初の1日を終えると1週間が始まります';

  @override
  String get inviteSheetLine =>
      '友だちにあなたのコードを送りましょう。友だちが最初の1日（5枚のカード）を終えると、ふたりともAstute+を1週間使えます。';

  @override
  String get inviteYourCode => 'あなたのコード';

  @override
  String get inviteCopy => 'コピー';

  @override
  String get inviteSend => '招待を送る';

  @override
  String inviteRules(int cap) {
    return 'Astute+を使ったことのない新しいアカウントが対象です。あなたが受け取れるのは年に$cap週間までです。';
  }

  @override
  String inviteWeeksSoFar(int n, int cap) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今年は$cap週間のうち$n週間',
    );
    return '$_temp0';
  }

  @override
  String inviteCapped(int cap) {
    return '今年の$cap週間はすべて受け取りました。友だちは引き続き1週間を受け取れます。';
  }

  @override
  String inviteMessage(String code, String link) {
    return 'Astuteに招待します。1日5枚のカードで頭を鍛えるアプリです。私のコード$codeを使って最初の1日を終えると、ふたりともAstute+を1週間使えます。\n$link';
  }

  @override
  String inviteMessageCapped(String code, String link) {
    return 'Astuteに招待します。1日5枚のカードで頭を鍛えるアプリです。私のコード$codeを使って最初の1日を終えると、Astute+を1週間使えます。\n$link';
  }

  @override
  String get inviteCodeTitle => '友だちのコード';

  @override
  String get inviteCodeLine =>
      '友だちから届いたコードを入力してください。最初の1日を終えると、ふたりともAstute+を1週間使えます。';

  @override
  String get inviteCodeUse => 'コードを使う';

  @override
  String get inviteCodeWaitingLine =>
      '最初の1日、5枚のカードを終えてください。そこからAstute+の1週間が始まります。あなたにも、招待してくれた友だちにも。';

  @override
  String get inviteRefusedUnknown => 'そのコードは見つかりません。文字を確かめて、もう一度お試しください。';

  @override
  String get inviteRefusedOwn => 'それはあなたのコードです。友だちに送りましょう。';

  @override
  String get inviteRefusedUsed => '友だちのコードはすでに使われています。';

  @override
  String get inviteRefusedLate => 'コードは作成から1週間以内の新しいアカウントが対象です。';

  @override
  String get inviteRefusedPlus => 'コードはAstute+を使ったことのないアカウントが対象です。';

  @override
  String get inviteSuccessTitle => 'Astute+の1週間を、友だちから。';

  @override
  String get inviteSuccessPlan => 'Astute+・1週間';

  @override
  String inviteSuccessUntil(String date) {
    return '$dateまで';
  }

  @override
  String get inviteSuccessFoot => '支払いも解約も不要です。その後は無料プランに戻ります。';

  @override
  String inviteEarned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '友だち$n人が最初の1日を終えました。あなたにAstute+を$n週間。',
    );
    return '$_temp0';
  }

  @override
  String get firstDayTitle => '最初の1日、完了';

  @override
  String firstDayRight(int right, int total) {
    return '$total問中$right問正解でした。';
  }

  @override
  String get firstDayRemind => '明日お知らせを受け取る';

  @override
  String firstDayReminded(String time) {
    return '明日$timeにお知らせします。';
  }

  @override
  String firstDaySureEven(int sure, int right, int total) {
    return '自信は$sure%、$total問中$right問正解。ほぼぴったりです。';
  }

  @override
  String firstDaySureUnder(int sure, int right, int total) {
    return '自信は$sure%、$total問中$right問正解。思っているより、あなたは知っています。';
  }

  @override
  String firstDaySureOver(int sure, int right, int total) {
    return '自信は$sure%、$total問中$right問正解。数日で、あなたの「間違いない」の価値が見えてきます。';
  }

  @override
  String get firstDayOpensTomorrow => '明日';

  @override
  String get firstDaySeeYou => 'また明日';

  @override
  String get earlyReadingTag => '暫定';

  @override
  String earlyReadingAll(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$level%と答えたのは$n回、すべて正解でした',
      two: '$level%と答えたのは2回、2回とも正解でした',
      one: '$level%と答えたのは1回、正解でした',
    );
    return 'ここまで：$_temp0。';
  }

  @override
  String earlyReadingNone(int level, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$level%と答えたのは$n回、すべて不正解でした',
      two: '$level%と答えたのは2回、2回とも不正解でした',
      one: '$level%と答えたのは1回、不正解でした',
    );
    return 'ここまで：$_temp0。';
  }

  @override
  String earlyReadingSome(int level, int n, int right) {
    return 'ここまで：$level%と答えたのは$n回、そのうち$right回正解でした。';
  }

  @override
  String get journeyClearEyebrow => '今週の公開';

  @override
  String journeyClearBlind(String subject) {
    return 'あなたの盲点：$subject';
  }

  @override
  String journeyClearStrong(String subject) {
    return 'あなたの強み：$subject';
  }

  @override
  String journeyClearShare(String pct, int n) {
    return 'この分野の直近$n回の正解率は$pct。';
  }

  @override
  String journeyClearMemoryDays(int days, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日後',
    );
    return '$_temp0も、$of枚中$right枚を覚えています。';
  }

  @override
  String journeyClearMemoryWeeks(int weeks, int right, int of) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks週間後',
    );
    return '$_temp0も、$of枚中$right枚を覚えています。';
  }

  @override
  String get journeyClearBlindNotYet => '2つの分野でそれぞれ6回答えると、いちばん間違える分野がここに出ます。';

  @override
  String get journeyClearStrongNotYet => '1つの分野で6回答えると、いちばん得意な分野がここに出ます。';

  @override
  String journeyClearSureNotYet(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '自信の度合いを添えた回答があと$n件で、ここに暫定の結果が出ます。',
    );
    return '$_temp0';
  }

  @override
  String get journeyClearMemoryNotYet =>
      'カードは2日後、7日後、21日後に戻ってきます。いくつ覚えているかがここに出ます。';

  @override
  String get journeyPreviewDoor => '毎週ひとつずつ公開。残りは Astute+ で。';

  @override
  String weekSheetOf(String date) {
    return '$dateからの週';
  }

  @override
  String weekSheetRightValue(int right, int n) {
    return '$n問中$right問';
  }

  @override
  String get weekSheetRightLabel => '正解';

  @override
  String weekSheetAcross(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n回の回答から',
    );
    return '$_temp0';
  }

  @override
  String get weekSheetOverLabel => '自信過剰な分野';

  @override
  String get weekSheetMemoryLabel => 'まだ覚えていること';

  @override
  String get weekSheetAccount => 'どのスマホでもこの1週間を残す';

  @override
  String giftTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日間、Astute+はあなたのものです。',
    );
    return '$_temp0';
  }

  @override
  String get giftMark => 'あなたのもの';

  @override
  String get giftLine => 'カード登録なし、解約も不要です。';

  @override
  String get giftStepEndLine => '無料プランに戻ります。請求はありません。';

  @override
  String get giftStart => '読みはじめる';

  @override
  String giftEndsSoon(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+はあと$days日間あなたのものです。',
      one: 'Astute+は今日が最終日です。',
    );
    return '$_temp0';
  }

  @override
  String giftPlanUntil(String date) {
    return 'Astute+ · $dateまでプレゼント';
  }

  @override
  String get giftEndEyebrow => 'プレゼント期間が終わりました';

  @override
  String giftEndTitle(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Astute+と過ごした$days日間。',
    );
    return '$_temp0';
  }

  @override
  String get giftEndDaysLabel => '読んだ日';

  @override
  String giftEndBackRight(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '間違えて、次は正解',
    );
    return '$_temp0';
  }

  @override
  String get giftLossTitle => '今日から無料プランでは';

  @override
  String giftLossRandom(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '5枚のうち$n枚はランダムに届きます。',
    );
    return '$_temp0';
  }

  @override
  String get giftLossMisses => '間違えたカードは5枚の中に戻らず、「探す」で待っています。';

  @override
  String get giftLossAsk => '各カードのアシスタントはAstute+専用です。';

  @override
  String get giftKeep => 'Astute+を続ける';

  @override
  String sixthRandomToday(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日の5枚のうち$n枚はランダムでした。',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTodayPlus => 'Astute+なら、5枚すべてがあなたのために選ばれていました。';

  @override
  String sixthRandomTomorrow(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '明日の5枚のうち$n枚はランダムです。',
    );
    return '$_temp0';
  }

  @override
  String get sixthRandomTomorrowPlus =>
      'Astute+なら5枚すべてをあなたのために。あなたのミックスから、あなたのレベルで。';

  @override
  String sixthSureWrong(String sure) {
    return '今日、$sure自信があったカードを間違えました。';
  }

  @override
  String get sixthSureWrongPlus => 'Astute+なら、そのカードは5枚の中に戻ってきます。';

  @override
  String sixthMisses(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '間違えたカード$n枚が戻ってきて、「探す」で待っています。',
    );
    return '$_temp0';
  }

  @override
  String get sixthMissesPlus => 'Astute+なら、間違えたカードが1日1枚ずつ5枚の中に戻ります。';

  @override
  String sixthLevel(String subject, int right, int of) {
    return '$subjectでは$of問中$right問正解しています。';
  }

  @override
  String sixthLevelPlus(String subject) {
    return 'Astute+なら、$subjectのカードが1段階上がります。';
  }

  @override
  String get paywallScience =>
      'キャリブレーションは測定でき、フィードバックで鍛えられます。Astuteはあなたのキャリブレーションを測ります。';

  @override
  String get paywallScienceSource => '予測研究：Tetlock、Mellers';

  @override
  String get paywallWarnBefore => '請求の2日前にお知らせします';

  @override
  String get plusInTheAppAndroid =>
      'Astute+はアプリで利用できます。AndroidにAstuteをダウンロードして無料体験を始めましょう。iPhone版はまもなく登場します。';

  @override
  String get exploreCapTitle => '今日の「探す」はここまで。';

  @override
  String exploreCapLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日の5枚のほかに$n枚読みました。続きはまた明日。',
    );
    return '$_temp0';
  }

  @override
  String get exploreCapPlus => 'Astute+なら「探す」に終わりはありません。';

  @override
  String todayLineSure(int right, int asked, int sure) {
    return '昨日は$asked問中$right問正解、自信は$sure%でした。';
  }

  @override
  String todayLineRight(int right, int asked) {
    return '昨日は$asked問中$right問正解。';
  }

  @override
  String get todayLineRead => '昨日は5枚すべて読みました。';

  @override
  String todayLineFirstSubject(String subject) {
    return '今日は初めての$subjectのカード。';
  }

  @override
  String freezeSavedLine(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days日お休みでしたが、連続記録は守られています。',
      one: '昨日はお休みでしたが、連続記録は守られています。',
    );
    return '$_temp0';
  }

  @override
  String freezeCoversLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '1日休んでも連続記録は続きます。フリーズは$n個。',
      one: '1日休んでも連続記録は続きます。フリーズは1個。',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentEyebrow => '連続';

  @override
  String streakMomentUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '日',
      one: '日',
    );
    return '$_temp0';
  }

  @override
  String get streakMomentWeek => 'まる1週間。明日は5枚のうち、あなたのために選ぶカードが1枚増えます。';

  @override
  String streakMomentNext(int next) {
    return '明日で$next日。';
  }

  @override
  String get deeperWatchMore => '動画で見る';

  @override
  String get introTopicsTitle => '20の分野';

  @override
  String get introMixTitle => 'ミックスはあなたが決める';

  @override
  String get introMixLine => '分野を下げれば減り、切ればなくなります。';

  @override
  String get introThirtyTitle => '1日2分';

  @override
  String get introThirtyLine => '通知が1つ、カードが5枚、そして途切れさせたくない連続記録。';

  @override
  String introNotifyWhen(String time) {
    return '明日 $time';
  }

  @override
  String get introNotifyLine => '今日の5枚が届いています。';

  @override
  String get introOneOfFive => '1 / 5';

  @override
  String get introDayOne => '2日目';

  @override
  String get introTapTomorrow => '明日タップして答えを見る';

  @override
  String get introDayOneTomorrow => '1日目 · 今日';

  @override
  String get introDaySevenStreak => '7日目 · 初めての連続記録';

  @override
  String get introRainLine => '毎朝、20の分野すべてから新しい5枚。';

  @override
  String get gameStepSixty1 => '8つの主張、1分間';

  @override
  String get gameStepSixty2 => 'すばやく正誤をタップ';

  @override
  String get gameStepSixty3 => '連続正解を続けよう';

  @override
  String get gameStepBigger1 => '2枚のカード、2つの数字';

  @override
  String get gameStepBigger2 => '大きい方をタップ';

  @override
  String get gameStepBigger3 => '本当の数字を知ろう';

  @override
  String get gameStepRange1 => '数字を予想';

  @override
  String get gameStepRange2 => '範囲の幅を選ぶ';

  @override
  String get gameStepRange3 => '狭くて正解なら高得点';

  @override
  String get gameStepOrder1 => '歴史の4つの瞬間';

  @override
  String get gameStepOrder2 => '順番に並べよう';

  @override
  String get gameStepOrder3 => '年が明らかに';

  @override
  String get gameVerdictTop => 'パーフェクト！';

  @override
  String get gameVerdictGood => 'すばらしい！';

  @override
  String get gameVerdictOk => 'よくできました';

  @override
  String get gameVerdictLow => 'その調子';

  @override
  String get gameNoBest => 'はじめての挑戦';

  @override
  String get personalWhyTitle => '学ぶ理由は？';

  @override
  String get personalWhyLine => 'いちばん近いものを選んでください。';

  @override
  String get personalWhyWork => '仕事のため';

  @override
  String get personalWhyWorkLine => '仕事でもっと鋭く';

  @override
  String get personalWhyCuriosity => '好奇心から';

  @override
  String get personalWhyCuriosityLine => '物事の仕組みを知りたい';

  @override
  String get personalWhyImpress => '人を驚かせたい';

  @override
  String get personalWhyImpressLine => '食事の席で話せるネタを';

  @override
  String get personalTimeTitle => '1日にどれくらい？';

  @override
  String get personalTimeLine => '少しずつ毎日が、たまに長くより続きます。';

  @override
  String personalMinutes(int minutes) {
    return '$minutes分';
  }

  @override
  String get personalTime2Line => 'コーヒー1杯分';

  @override
  String get personalTime5Line => '5枚をゆっくり';

  @override
  String get personalTime10Line => '5枚とその理由まで';

  @override
  String get personalWhenTitle => 'いつ読むことが多い？';

  @override
  String get personalWhenLine => 'その時間にお知らせします。いつでも変更できます。';

  @override
  String get personalWhenMorning => '朝';

  @override
  String get personalWhenLunch => '休憩中';

  @override
  String get personalWhenEvening => '夜';

  @override
  String get personalGoalTitle => '目標を決めよう';

  @override
  String personalGoalLine(int minutes) {
    return '1日$minutes分。何日連続で続ける？';
  }

  @override
  String get personalGoalUnit => '日連続';

  @override
  String get personalGoalPopular => 'おすすめ';

  @override
  String personalGoalCommit(int days) {
    return '$days日続ける';
  }

  @override
  String get personalGoalMeaning3 => 'まずはお試し';

  @override
  String get personalGoalMeaning3Line => '自分に合うか確かめるのに十分。';

  @override
  String get personalGoalMeaning7 => 'まる1週間';

  @override
  String get personalGoalMeaning7Line => '7日で35枚。';

  @override
  String get personalGoalMeaning14 => 'まる2週間';

  @override
  String get personalGoalMeaning14Line => '14日で70枚。';

  @override
  String get personalGoalMeaning30 => 'まる1か月';

  @override
  String get personalGoalMeaning30Line => '30日で150枚。';

  @override
  String personalGoalCards(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新しく知ることが$count個',
    );
    return '$_temp0';
  }

  @override
  String get paywallWhyWorkTitle => '仕事で、\nもうだまされない。';

  @override
  String get paywallWhyWorkMark => 'だまされない。';

  @override
  String get paywallWhyCuriousTitle => '好奇心は強く、\nだまされにくく。';

  @override
  String get paywallWhyCuriousMark => '好奇心は強く、';

  @override
  String get paywallWhyImpressTitle => 'いちばんの話題。\nしかも、本当。';

  @override
  String get paywallWhyImpressMark => '本当。';

  @override
  String streakGoalKept(int goal) {
    return '$goal日連続：目標達成。';
  }

  @override
  String streakGoalToGo(int goal, int left) {
    return '目標は$goal日連続。あと$left日。';
  }

  @override
  String get moreLikeThis => 'これをもっと';

  @override
  String moreOfSubject(String subject) {
    return '$subjectを増やす';
  }

  @override
  String lessOfSubject(String subject) {
    return '$subjectを減らす';
  }

  @override
  String get notifPreTitle => '今日の5枚を、時間どおりに';

  @override
  String get notifPreLine => '1日1回だけ、あなたを待つ問いをお知らせします。時間はプロフィールで変更できます。';

  @override
  String get notifPreYes => 'オンにする';

  @override
  String get notifPreNotNow => '今はしない';

  @override
  String placePillNear(String place) {
    return '$placeの近く';
  }

  @override
  String placePillIn(String place) {
    return '$place';
  }

  @override
  String get newsAllOfToday => '今日のすべて';

  @override
  String get newsTodaysNews => '今日のニュース';

  @override
  String get newsOverview => '概要';

  @override
  String get newsExplainSimply => 'やさしく解説';

  @override
  String get newsTwoSides => '二つの立場';

  @override
  String get newsHowWeGotHere => 'ここまでの経緯';

  @override
  String get newsListen => '聴く';

  @override
  String get newsListenAll => 'すべて聴く';

  @override
  String newsMinutes(int n) {
    return '$n分';
  }

  @override
  String newsDeskToday(String desk) {
    return '今日の$desk';
  }

  @override
  String newsStories(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n件');
    return '$_temp0';
  }

  @override
  String get newsSeeAll => 'すべて見る';

  @override
  String get newsLead => 'トップ';

  @override
  String get newsMoreLikeThis => 'このような記事をもっと？';

  @override
  String get newsSourcesChecked => 'すべての事実を照合済み';

  @override
  String get profileTipTitle => '自分好みに';

  @override
  String get profileTipLine => 'プロフィールでは、分野の変更、身につけたいスキルの選択、リマインダーの時間の変更ができます。';

  @override
  String get profileTipOpen => 'プロフィールを開く';

  @override
  String get profileTipLater => 'あとで';

  @override
  String get profileTipEyebrow => 'プロフィールで';

  @override
  String get notifPreNow => '今';

  @override
  String get profileTipShort => 'これらはいつでもプロフィールで変えられます。';

  @override
  String get profileTipSubjects => '分野';

  @override
  String get profileTipSkills => 'スキル';

  @override
  String get profileTipReminder => 'リマインダー';

  @override
  String get profileGuideTitle => 'ここでAstuteを自分好みに';

  @override
  String get profileGuideLine => '分野とスキルはこの下、リマインダーは歯車の中です。';

  @override
  String get profileGuideClose => '閉じる';

  @override
  String get learnTitle => '学ぶ';

  @override
  String get learnLine => '10分から1時間まで。使える時間で選ぼう。';

  @override
  String get learnMiniTitle => 'コース';

  @override
  String get learnMiniLine => 'ひとつのテーマを10枚で、やさしい順に。';

  @override
  String get learnMiniDuration => '10枚・約10分';

  @override
  String learnLevel(int n) {
    return 'レベル$n';
  }

  @override
  String get learnCoursesTitle => 'コース';

  @override
  String get learnCoursesLine => '読む・聴く・観る、長めのレッスン。';

  @override
  String learnCourseDuration(int n, int minutes) {
    return '$nレッスン・$minutes分';
  }

  @override
  String get learnBooksTitle => '本';

  @override
  String get learnBooksLine => '1冊まるごと約15分で。';

  @override
  String get learnBookDuration => '約15分・読むか聴くか';

  @override
  String get learnContinueCourse => 'コースで続ける';

  @override
  String get learnSeeAll => 'すべて見る';

  @override
  String get learnMiniKicker => 'コース';

  @override
  String get learnCourseKicker => 'このテーマのコース';

  @override
  String coverMiniLabel(int n) {
    return 'コース · $n枚';
  }

  @override
  String get coverCourseLabel => 'コース';

  @override
  String signingInWithMethod(String method) {
    return '$methodでサインイン中…';
  }

  @override
  String get signInVeilDone => 'サインインしました';

  @override
  String get signInVeilLine => 'あなたの記録を守っています';

  @override
  String get tfWhy => '理由';

  @override
  String get tfRightShort => '正解。';

  @override
  String tfWrongShort(String side) {
    return '答えは$side。';
  }

  @override
  String get fiveIntroHead => '5つの問い。5つの分野。\nスコアは1つ。';

  @override
  String get fiveIntroLine => '今日は全員が同じ5問。答えて確定し、みんなの中での位置を確かめよう。';

  @override
  String get fiveIntroMinutes => '約2分';

  @override
  String fiveIntroPoints(int max) {
    return '$maxポイント';
  }

  @override
  String fiveIntroPlayers(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'これまでに$n人がプレイ',
    );
    return '$_temp0';
  }

  @override
  String fiveIntroStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n日連続',
    );
    return '$_temp0';
  }

  @override
  String get fiveStart => 'プレイ';

  @override
  String fiveResume(int n, int total) {
    return '続ける · $n/$total';
  }

  @override
  String fiveVerdict(String right) {
    String _temp0 = intl.Intl.selectLogic(right, {
      '0': '今日の5問は手強かった。',
      '1': '1問正解。明日また5問。',
      '2': '2問正解。悪くない。',
      '3': '3問正解。堅実。',
      '4': '4問正解。鋭い。',
      '5': '5問全問正解。完璧。',
      'other': '$right問正解。',
    });
    return '$_temp0';
  }

  @override
  String get fiveReview => '振り返る';

  @override
  String get fiveScore => 'スコア';

  @override
  String paywallFreeFirst(int n) {
    return '最初の$n枚';
  }

  @override
  String get xwTitle => '今日のクロスワード';

  @override
  String get xwTile => 'クロスワード';

  @override
  String get xwSkill => '記憶';

  @override
  String get xwAsks => '今日のニュースを、小さな盤面で。';

  @override
  String get xwRules =>
      '毎朝その日のニュースから作る小さなクロスワード。答えはどれも記事の中の言葉で、ヒントは記事そのものの一文です。読んだことがどれだけ残っているかを測ります。';

  @override
  String get xwHow => '答えは4〜8文字のアルファベットで、スペースやアクセントはありません。';

  @override
  String get xwMadeFrom => '元にした記事';

  @override
  String get xwEvergreen => '今日はニュースが少ないため、変わらない事実で盤面を作りました。';

  @override
  String xwWordCount(int count) {
    return '$count語';
  }

  @override
  String xwStoryCount(int count) {
    return '$count本の記事';
  }

  @override
  String get xwAcross => 'ヨコ';

  @override
  String get xwDown => 'タテ';

  @override
  String xwClueHead(int number, String direction) {
    return '$direction$number';
  }

  @override
  String get xwClues => 'ヒント';

  @override
  String get xwReveal => '表示';

  @override
  String get xwRevealHint => '1文字・単語・盤面を表示';

  @override
  String get xwDelete => '消去';

  @override
  String get xwPrev => '前のヒント';

  @override
  String get xwNext => '次のヒント';

  @override
  String get xwCheck => 'チェック';

  @override
  String get xwCheckHint => '1文字・単語・盤面をチェック';

  @override
  String get xwCheckLine => '違う文字に印が付きます。答えは表示されません。';

  @override
  String get xwRevealLine => '表示した文字は記録されます。';

  @override
  String get xwThisLetter => 'この文字';

  @override
  String get xwThisWord => 'この単語';

  @override
  String get xwWholeGrid => '盤面全体';

  @override
  String xwOff(int count) {
    return 'もう少し：$count文字が違います。';
  }

  @override
  String xwCheckOff(int count) {
    return '$count文字が違います。';
  }

  @override
  String get xwCheckFine => 'ここまではすべて正解です。';

  @override
  String get xwCheckEmpty => 'まだチェックできる文字がありません。';

  @override
  String xwChecked(int count) {
    return '違う文字を$count個指摘しました。';
  }

  @override
  String get xwMarked => '違う印付き';

  @override
  String xwSolved(String time) {
    return '$timeで完成';
  }

  @override
  String get xwClean => 'すべて自力で。';

  @override
  String get xwFromNews => 'どの言葉も今日のニュースにありました。';

  @override
  String xwHelped(int count) {
    return '$count文字の表示で完成。';
  }

  @override
  String get xwTime => '時間';

  @override
  String get xwShown => '表示した文字';

  @override
  String get xwWords => '言葉';

  @override
  String get xwStories => '元にした記事';

  @override
  String xwSquare(int row, int column, String letter) {
    return '$row行$column列、$letter';
  }

  @override
  String get xwEmpty => '空白';

  @override
  String get newsWeek => '今週';

  @override
  String get newsWeekTitle => '今週のニュース';

  @override
  String newsWeekInMinutes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n分でわかる今週',
    );
    return '$_temp0';
  }

  @override
  String newsWeekCount(int stories, int themes) {
    String _temp0 = intl.Intl.pluralLogic(
      themes,
      locale: localeName,
      other: '$themesつのテーマ',
    );
    String _temp1 = intl.Intl.pluralLogic(
      stories,
      locale: localeName,
      other: '$stories本の記事',
    );
    return '$_temp0・$_temp1';
  }

  @override
  String newsWeekSoFar(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'これまで$n日分のニュース',
    );
    return '$_temp0';
  }

  @override
  String get newsWeekListen => 'まとめを聴く';

  @override
  String get newsWeekIntro => '今週のニュースです。';

  @override
  String get newsWeekOutro => '今週は以上です。もっと知りたいときは、アプリでいつでも記事を読めます。';

  @override
  String get newsWeekEmptyTitle => '今週のまとめはまだ作成中です';

  @override
  String get newsWeekEmptyBody => '毎朝のニュースが加わっていきます。1〜2日後にまた来れば、1週間を数分で振り返れます。';

  @override
  String get newsWeekTop => '主なニュース';

  @override
  String get newsWeekOpen => 'まとめを読む';

  @override
  String storyCardKind(int n) {
    return 'ストーリー · $n場面';
  }

  @override
  String get storyCardPlay => 'タップして再生';

  @override
  String get todayCoverFull => '全画面';

  @override
  String get todayCoverStory => 'ストーリー';

  @override
  String get todayCoverStart => 'はじめる';

  @override
  String get todayCoverPlay => '再生';

  @override
  String get todayCoverHint => '全画面で開きます';

  @override
  String get todayFullContinue => '続ける';

  @override
  String get playerPlaying => '再生中';

  @override
  String get playerPreparing => '準備中';

  @override
  String get playerPaused => '一時停止中';

  @override
  String get playerContinueListening => '続きを聴く';

  @override
  String get playerPlayingFromQueue => 'キューから再生中';

  @override
  String get playerPlayingFromCourse => 'コースから再生中';

  @override
  String get playerSpeed => '速度';

  @override
  String get playerSleep => 'スリープ';

  @override
  String get sharpenCheckEyebrow => '使ってみる';

  @override
  String get sharpenCheckRight => '正解';

  @override
  String get sharpenCheckNotQuite => '惜しい';

  @override
  String get sharpenExerciseEyebrow => '今週';

  @override
  String get sharpenExerciseTake => 'やってみる';

  @override
  String get sharpenExerciseTaken => '今週のリストに追加済み';

  @override
  String get sharpenExerciseDone => '完了にする';

  @override
  String get sharpenExerciseDoneSaid => '完了。よく続けました。';

  @override
  String get sharpenTakeawayTitle => '持ち帰る一言';

  @override
  String get sharpenTakeawayLine => '一文を選ぶか、自分で書いてください。プロフィールに残ります。';

  @override
  String get sharpenTakeawayHint => '自分の言葉で';

  @override
  String get sharpenTakeawayKeep => '残す';

  @override
  String get sharpenTakeawayKept => 'プロフィールに保存しました';

  @override
  String sharpenReviewEyebrow(String title) {
    return '『$title』からもう一度';
  }

  @override
  String get sharpenTakeawaysProfile => '持ち帰った言葉';

  @override
  String paywallTrustLine(String date) {
    return '$dateまでに解約すれば料金はかかりません';
  }

  @override
  String get paywallRemindNote => '無料体験が終わる2日前にお知らせします';

  @override
  String get paywallGetTitle => '手に入るもの';

  @override
  String get paywallFaqTitle => 'よくある質問';

  @override
  String get paywallFaqIncludeQ => 'Astute+には何が含まれますか？';

  @override
  String get paywallFaqIncludeA =>
      'あなたのために選ばれた5枚すべて。日本語で解説するAIアシスタント。すべてのコース。1冊15分の本を、読んでも聴いても。つまずきを知らせる毎週のメモ。カードは今のところ英語です。';

  @override
  String get paywallFaqRefundQ => '返金はできますか？';

  @override
  String get paywallFaqRefundA =>
      'iPhoneではAppleが判断します。Appleに申請してください。AndroidではGoogleに申請するか、私たちにご連絡ください。';

  @override
  String get paywallFaqForgetQ => '解約を忘れたら？';

  @override
  String get paywallFaqForgetA =>
      'Astuteの通知が許可されていれば、無料体験が終わる2日前にお知らせします。それでも請求された場合は、AppleまたはGoogleに返金を申請できます。';

  @override
  String get paywallFaqCancelQ => '解約方法は？';

  @override
  String get paywallFaqCancelA =>
      'いつでもストアのサブスクリプションから：iPhoneは設定でお名前、サブスクリプションの順に、AndroidはPlayストアのお支払いと定期購入から。アプリでは「プロフィール → 設定 → サブスクリプションを管理」からも可能です。';

  @override
  String get paywallFaqBeginnerQ => '初心者でも大丈夫？';

  @override
  String get paywallFaqBeginnerA =>
      'はい。カードはあなたのレベルから始まり、回答に合わせて変わります。どのカードにも解説があるので、予備知識は不要です。';

  @override
  String get paywallFaqMissQ => '1日休んだら？';

  @override
  String get paywallFaqMissA =>
      '何も失われません。読んだ日はいつでも開き直せ、明日のカードも待っています。取り戻す必要はありません。';

  @override
  String get paywallReviewsTitle => '読者の声';

  @override
  String get paywallReviewSource => 'Google Play';

  @override
  String paywallReviewTranslated(String language) {
    return '$languageからの翻訳';
  }

  @override
  String get paywallLangItalian => 'イタリア語';

  @override
  String get paywallTlToday => '今日';

  @override
  String get paywallTlTodayLine => 'フルアクセス：すべてのカード、コース、本';

  @override
  String get paywallTlRemindLine => 'お知らせします';

  @override
  String get paywallTlAlmostLine => '無料体験がまもなく終了';

  @override
  String get paywallTlStartLine => '24時間前までに解約していなければ、プランが始まります';

  @override
  String paywallHeroTitle(String month) {
    return '$monthには、もっと鋭く';
  }

  @override
  String paywallHeroPlan(String subjects) {
    return 'あなたのプラン：$subjects・1日5枚';
  }

  @override
  String get paywallHeroPlanPlain => 'あなたのプラン：レベルに合わせて1日5枚';

  @override
  String paywallFinishBy(String date) {
    return '$dateまでに道のりを完了';
  }

  @override
  String get paywallBilledMonthly => '毎月のお支払い';

  @override
  String paywallCancelBefore(String date) {
    return '$dateの24時間前までに解約すれば無料';
  }

  @override
  String paywallTryFor(String price) {
    return '$priceで試す';
  }

  @override
  String get paywallContinue => '続ける';

  @override
  String get paywallTrialHowTitle => '無料体験のしくみ';

  @override
  String get paywallCompareTitle => '無料版とAstute+';

  @override
  String get paywallCompareFree => '無料';

  @override
  String get paywallCompareDaily => '1日5枚のカード';

  @override
  String get paywallCompareWeekly => '今週の本';

  @override
  String get libraryTitle => 'ライブラリ';

  @override
  String libraryBooks(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n冊');
    return '$_temp0';
  }

  @override
  String get libraryMyList => '保存済み';

  @override
  String get libraryStarted => '読みかけ';

  @override
  String get libraryFinished => '読了';

  @override
  String get libraryEmptyMyList => '本のページから保存して、あとで読めます。';

  @override
  String get libraryEmptyStarted => '読み始めた本がここに並びます。';

  @override
  String get libraryEmptyFinished => '最後まで読んだ本がここに並びます。';

  @override
  String get libraryBrowseBooks => '本を見る';

  @override
  String libraryProfileValue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'リストに$n冊',
      zero: 'あなたの本とカード',
    );
    return '$_temp0';
  }

  @override
  String get bookAddToList => 'マイリストに保存';

  @override
  String get bookRemoveFromList => 'マイリストから外す';

  @override
  String get bookAddedToList => 'リストに保存しました';

  @override
  String get bookRemovedFromList => 'リストから外しました';

  @override
  String sjKicker(String subject) {
    return 'あなたの$subjectの旅';
  }

  @override
  String sjIdeasIn(int n, String subject) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$subjectで学んだアイデア',
    );
    return '$_temp0';
  }

  @override
  String get sjRight => '正解';

  @override
  String get sjThisWeek => '今週';

  @override
  String get sjToReview => '復習';

  @override
  String get sjWeeks => '直近8週間';

  @override
  String get sjWeeksLine => '週ごとに学んだアイデア';

  @override
  String sjWeeksEmpty(String subject) {
    return '$subjectのカードを何枚か読むと、ここに週が記録されます。';
  }

  @override
  String sjLessons(int done, int total) {
    return '$totalレッスン中$done';
  }

  @override
  String get sjContinue => '続ける';

  @override
  String get sjFinished => '読了';

  @override
  String sjReviewDue(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '復習するアイデア$n件',
    );
    return '$_temp0';
  }

  @override
  String get sjReviewLine => '忘れる前にもう一度答えましょう。';

  @override
  String sjLockedTitle(String subject) {
    return '$subjectの旅をすべて見る';
  }

  @override
  String sjLockedLine(String subject) {
    return '道のりのすべてのステップ、正答率、週ごとの記録、忘れる前に復習すべきもの。すべて$subjectで。';
  }

  @override
  String get sjUnlock => 'Astute+で解除';

  @override
  String coursesIndexLine(int subjects, int courses) {
    return '$subjects分野・$coursesコース';
  }

  @override
  String coursesSubjectLine(int courses, int lessons) {
    return '$coursesコース・$lessonsレッスン';
  }

  @override
  String get voiceLimitEyebrow => 'リスニング';

  @override
  String get voiceLimitFreeTitle => '今日の無料リスニングはここまで';

  @override
  String get voiceLimitFreeBody =>
      '無料プランでは、毎日いくつかのニュースとレッスンを聴けます。Astute+なら、このまま聴き続けられます。';

  @override
  String get voiceLimitFreeAction => 'Astute+で聴き続ける';

  @override
  String get voiceLimitNotNow => '今はしない';

  @override
  String get voiceLimitPlusTitle => '今日はたくさん聴きました';

  @override
  String voiceLimitPlusBody(String when) {
    return 'リスニングは$whenに再開します。それまでは、すべて読むことができます。';
  }

  @override
  String voiceLimitAtTime(String time) {
    return '$time';
  }

  @override
  String voiceLimitTomorrowAt(String time) {
    return '明日$time';
  }

  @override
  String get voiceLimitOk => 'OK';

  @override
  String get voiceUnavailableTitle => '今は聴くことができません';

  @override
  String get voiceUnavailableBody =>
      'しばらくしてからもう一度お試しください。その間も、ニュースとレッスンはすべて読めます。';

  @override
  String get voiceOfflineTitle => 'Astuteに接続できません';

  @override
  String get voiceOfflineBody => '接続を確認してから、もう一度再生をタップしてください。';

  @override
  String get voiceTomorrowTitle => '聴くのはまた明日';

  @override
  String get voiceTomorrowBody => 'この接続からは今日たくさん聴かれました。その間も、ニュースとレッスンはすべて読めます。';

  @override
  String get coursesEmptyTitle => 'コースは準備中です';

  @override
  String get coursesEmptyLine => '読んで聴ける長いコースを執筆中です。コースと本はもう楽しめます。';

  @override
  String get lessonSources => '出典';

  @override
  String get lessonKindRead => '読む';

  @override
  String get lessonKindListen => '聴く';

  @override
  String get lessonKindWatch => '観る';

  @override
  String coursesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nコース',
      one: '1コース',
    );
    return '$_temp0';
  }

  @override
  String lessonsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nレッスン',
      one: '1レッスン',
    );
    return '$_temp0';
  }

  @override
  String partsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nパート',
      one: '1パート',
    );
    return '$_temp0';
  }

  @override
  String lessonsDoneOf(int done, int total) {
    return '$totalレッスン中$done完了';
  }

  @override
  String doneOf(int done, int total) {
    return '$total中$done完了';
  }

  @override
  String hoursLabel(int h) {
    return '$h時間';
  }

  @override
  String hoursMinutesLabel(int h, int m) {
    return '$h時間$m分';
  }

  @override
  String get courseStart => 'コースを始める';

  @override
  String get courseStartAgain => '最初から';

  @override
  String courseContinueLesson(int n) {
    return '続ける · レッスン$n';
  }

  @override
  String get courseListenRest => '残りを聴く';

  @override
  String get courseListenAll => 'コースを聴く';

  @override
  String coursePart(int n) {
    return 'パート$n';
  }

  @override
  String lessonNumberA11y(String title, int n) {
    return '$title、レッスン$n';
  }

  @override
  String get lessonDoneA11y => '完了';

  @override
  String get lessonLockedA11y => 'ロック中';

  @override
  String get lessonLockedFirst => '先に前のレッスンを終えてください。';

  @override
  String lessonOfTotal(int n, int total) {
    return 'レッスン$n / $total';
  }

  @override
  String get lessonFinishCourse => 'コースを終える';

  @override
  String get lessonDoneNext => '完了、次へ';

  @override
  String get lessonListen => 'このレッスンを聴く';

  @override
  String get audioForward15 => '15秒進む';

  @override
  String get renewCancelIos => '自動更新されます。「設定」からいつでも解約できます。';

  @override
  String get renewCancelAndroid => '自動更新されます。Google Playからいつでも解約できます。';

  @override
  String learnForShelf(String skill) {
    return '学びたいこと：$skill';
  }

  @override
  String get learnForLine => '学びたいことのためのカード。';

  @override
  String get libraryForYou => 'おすすめ';

  @override
  String get threePicked => '今日のあなたのためのセレクト。約1分。';

  @override
  String get slotTitle => '今日のピック';

  @override
  String get slotSame => '今日はみんな同じ。';

  @override
  String get slotPicked => '今日のあなたのためのセレクト。';

  @override
  String get slotOpen => '開く';

  @override
  String get slotWatch => '見る';

  @override
  String slotHead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n問。スコアはひとつ。',
    );
    return '$_temp0';
  }

  @override
  String get messageHide => 'このメッセージを非表示';

  @override
  String get messageOpen => '開く';

  @override
  String get messageNotNow => '今はしない';

  @override
  String get playerBack15 => '15秒戻る';

  @override
  String get playerForward15 => '15秒進む';

  @override
  String get archiveSearchEvery => 'すべてのカードを検索';

  @override
  String get crowdTitle => '読者の答え';

  @override
  String get crowdTodayTitle => '今日のプレイヤーの答え';

  @override
  String get crowdSidesTitle => 'ほかの人の意見';

  @override
  String crowdRight(int pct) {
    return '$pct%が正解';
  }

  @override
  String crowdAnswers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count件の回答',
    );
    return '$_temp0';
  }

  @override
  String crowdPlayers(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '今日のプレイヤー$count人',
    );
    return '$_temp0';
  }

  @override
  String crowdFewSoFar(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'これまでに$count人が回答しました。',
    );
    return '$_temp0';
  }

  @override
  String crowdPct(int pct) {
    return '$pct%';
  }

  @override
  String get crowdYou => 'あなた';

  @override
  String get crowdRightAnswer => '正解';

  @override
  String get crowdAnswerMark => '正解';

  @override
  String crowdMedian(String value) {
    return '中央値：$value';
  }

  @override
  String crowdAverage(String value) {
    return '平均：$value';
  }

  @override
  String crowdSameSide(int pct) {
    return '$pct%があなたと同じ側';
  }

  @override
  String get crowdTooLow => '低すぎ';

  @override
  String get crowdTooHigh => '高すぎ';

  @override
  String subjLevelNode(int n) {
    return 'レベル$n';
  }

  @override
  String subjLevelToNext(int n, int next) {
    return 'レベル$nextまであと$nポイント';
  }

  @override
  String subjLevelRead(String subject) {
    return '$subjectを読む';
  }

  @override
  String get subjLevelDone => '完了';

  @override
  String subjLevelUpLine(String subject, int n) {
    return '$subject・レベル$n';
  }

  @override
  String subjLevelUpTitle(String tier) {
    return '「$tier」になりました。';
  }

  @override
  String get subjLevelUpGo => '続ける';

  @override
  String get subjTier1 => '好奇心旺盛';

  @override
  String get subjTier2 => '探究者';

  @override
  String get subjTier3 => 'エキスパート';

  @override
  String get subjTier4 => '学者';

  @override
  String get subjTier5 => 'マスター';

  @override
  String cardLevelChip(int n) {
    return 'LV. $n';
  }

  @override
  String dayEndKicker(String day, int n) {
    return '$day・$n枚';
  }

  @override
  String dayEndAll(String w, int n) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'three': '3枚すべて読みました。',
      'four': '4枚すべて読みました。',
      'five': '5枚すべて読みました。',
      'six': '6枚すべて読みました。',
      'other': '$n枚すべて読みました。',
    });
    return '$_temp0';
  }

  @override
  String dayEndSome(int read, int n) {
    return '$n枚中$read枚を読みました。';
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
      other: '$subjectであと$nポイント',
    );
    return '$_temp0';
  }

  @override
  String dayEndNextTier(String tier) {
    return '「$tier」になります。';
  }

  @override
  String dayEndNextLevel(int n) {
    return 'レベル$nに到達します。';
  }

  @override
  String get dayEndGo => 'また明日';

  @override
  String get improvingKickerFirst => '最初の1週間';

  @override
  String get improvingKicker => 'ここ数日';

  @override
  String improvingTitle(String subject) {
    return '$subjectの正解が増えています。';
  }

  @override
  String get improvingTitleAll => '正解が増えています。';

  @override
  String get improvingOutOf => '/ 10';

  @override
  String improvingDelta(int n, String day) {
    return '$day曜から +$n';
  }

  @override
  String get improvingCaption => 'ここ数日の正解率';

  @override
  String get improvingToday => '今日';

  @override
  String get improvingAlso => 'こちらも';

  @override
  String improvingRowOutOf(int n) {
    return '$n / 10';
  }

  @override
  String get improvingGo => '続ける';

  @override
  String get weekGoalKicker => '今週';

  @override
  String weekGoalTitle(String w) {
    String _temp0 = intl.Intl.selectLogic(w, {
      'zero': 'まだ1日もありません。',
      'one': '7日のうち1日。',
      'two': '7日のうち2日。',
      'three': '7日のうち3日。',
      'four': '7日のうち4日。',
      'five': '7日のうち5日。',
      'six': '7日のうち6日。',
      'other': '7日すべて達成。',
    });
    return '$_temp0';
  }

  @override
  String weekGoalNeed(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'あと$n日で今週達成です。',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalFull => '今週の目標を達成しました。';

  @override
  String get weekGoalMissed => '今週はもう達成できません。月曜からまた始めましょう。';

  @override
  String get weekGoalToday => '今日';

  @override
  String weekGoalRun(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n週連続で達成',
      zero: '達成した週はまだありません',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalRunNext => '今週が次の達成になるかもしれません。';

  @override
  String weekGoalJollies(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'フリーズ$n個。',
      one: 'フリーズ1個。',
      zero: 'フリーズはまだありません。',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalJollyHow => '1つにつき、休んだ1日を補えます。達成した週ごとに1つもらえます。';

  @override
  String get weekGoalGo => '続ける';

  @override
  String weekGoalNudgeTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '明日から$n日で今週達成',
      one: '今週の達成まであと1日',
    );
    return '$_temp0';
  }

  @override
  String get weekGoalNudgeBody => '明日は5枚で十分です。';

  @override
  String get journeyChapterWeekGoal => '今週の目標';

  @override
  String get journeyChapterLevels => 'レベル';

  @override
  String get lessHintTitle => '興味がない？';

  @override
  String lessHintBody(String subject) {
    return '下にドラッグ。明日から$subjectのカードが減ります。';
  }

  @override
  String get lessHintOk => 'わかった';

  @override
  String lessToast(String subject) {
    return '$subjectのカードを減らします';
  }

  @override
  String get lessToastWhen => '明日から';

  @override
  String understoodLess(String subject) {
    return '$subjectを少なめに。';
  }

  @override
  String understoodMonth(int after, int before) {
    return '明日から、月に$before枚ではなく約$after枚に。空いた分はほかの分野に回ります。';
  }

  @override
  String get understoodOk => 'それでいい';

  @override
  String get understoodChange => 'ミックスを変える';

  @override
  String get suggestEyebrow => '今週';

  @override
  String suggestLine(int n, String genre) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$genreのカードを$n枚、最後まで読みました。',
    );
    return '$_temp0';
  }

  @override
  String suggestMore(String genre) {
    return '$genreを増やす';
  }

  @override
  String get suggestNo => 'いいえ';

  @override
  String suggestDone(String genre) {
    return '明日から$genreが増えます';
  }

  @override
  String get skillsHubTitle => 'スキル';

  @override
  String get skillsHubLine => '知っていることより、できること。';

  @override
  String get skillsHubTop => 'いちばん鍛えたスキル';

  @override
  String skillsHubWeek(String n) {
    return '今週 $n';
  }

  @override
  String get skillsHubPick => '鍛えるものを選ぶ';

  @override
  String get skillMoves => '鍛えること';

  @override
  String skillMoveRead(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n枚読んだ',
      zero: 'これから',
    );
    return '$_temp0';
  }

  @override
  String get skillCards => 'カード';

  @override
  String get skillBooks => '鍛えるための本';

  @override
  String get skillBooksStart => 'ここから';

  @override
  String get skillTodayDone => '今日のトレーニングは完了です。';

  @override
  String get skillTodayMore => '続けてトレーニング';

  @override
  String get skillMoveNew => 'まだ試していません';

  @override
  String get skillTrain => '5分トレーニング';

  @override
  String get areaCanDo => 'できるようになること';

  @override
  String get areaContinue => '道のりを続ける';

  @override
  String get areaStart => '道のりを始める';

  @override
  String get areaStepDone => '完了';

  @override
  String get firstPairsTitle => 'どちらを開きますか？';

  @override
  String get firstPairsBody => '気になるほうをタップ。4回だけです。';

  @override
  String get firstPairsNeither => 'どちらでもない';

  @override
  String get firstMirrorTitle => 'あなたについて分かったこと';

  @override
  String firstMirrorLoves(String subjects) {
    return '惹かれている分野：$subjects';
  }

  @override
  String get firstMirrorOpen => '何でも歓迎とのことなので、幅広く始めます。';

  @override
  String get firstMirrorToday => '今日の5枚はここから作りました。読むたびに、あなたに近づきます。';

  @override
  String get firstMirrorWhen => '明日はいつ読みますか？';

  @override
  String get firstMirrorFix => '違います。直す';

  @override
  String get skillsPickLine => '上達したいものを選んでください。';

  @override
  String get sixthMore => '5枚で終わりじゃない。';

  @override
  String get sixthMoreLine => '「探す」で新しいカードと本が待っています。';

  @override
  String get goalsTitle => 'コース';

  @override
  String get goalsLine => '目標はひとつ、一歩ずつ。';

  @override
  String goalStep(int n) {
    return 'ステップ$n';
  }

  @override
  String get goalFirst => '今の実力は？';

  @override
  String get goalFirstLine => '始める前に3つの質問';

  @override
  String get goalProve => '確かめよう';

  @override
  String get goalProveLine => '新しい質問、ヒントなし';

  @override
  String get goalStart => '始める';

  @override
  String get goalGoOn => '続ける';

  @override
  String get goalUnlock => 'すべてのコースを解除';

  @override
  String get goalFreeLine => '最初に始めたコースは、最後まで無料です。';

  @override
  String goalScore(int n, int m) {
    return '$m問中$n問';
  }

  @override
  String get goalBefore => '前';

  @override
  String get goalNow => '今';

  @override
  String get goalNotYet => 'あと少し。';

  @override
  String get goalNotYetLine => 'ステップを見直して、新しい質問に挑戦しましょう。';

  @override
  String get goalAgain => '見直す';

  @override
  String get goalNext => '次のコースを選ぶ';

  @override
  String get goalReached => '目標達成';

  @override
  String get goalSaid => '最初の答え';

  @override
  String get goalTry => '試してみる';

  @override
  String get goalLater => '1週間後';

  @override
  String get goalLaterLine => '身についたか確かめよう';

  @override
  String get goalKept => '身についています。';

  @override
  String get hardTitle => 'ほとんどの人が間違える';

  @override
  String get hardLine => 'あなたは？';

  @override
  String get hardRight => 'が正解';

  @override
  String get journeySaySure => '答えたときの自信';

  @override
  String get journeyAreRight => '実際の正答率';

  @override
  String get newsAsk => 'このニュースについて質問';

  @override
  String get newsAskMatters => 'なぜ重要？';

  @override
  String get newsAskNext => 'これからどうなる？';

  @override
  String get newsAskMe => '自分にどう関係する？';

  @override
  String get newsAskMore => '続けて質問…';

  @override
  String get newsAskNote => 'AIが書いた回答です。誤りもあり得ます。';

  @override
  String lessonUpNext(int n, int total) {
    return '次は · レッスン$n / $total';
  }

  @override
  String firstDayOfGoal(String n, String goal) {
    return '$n / $goal';
  }

  @override
  String get aiWordsTitle => 'Claudeに送ってもいいですか？';

  @override
  String get aiWordsBody =>
      '書いた内容は、Anthropic社のAI「Claude」に送られます。名前は送られません。週のメモには、その週の数字も送られます。「プロフィール → 設定」からいつでも変更できます。';

  @override
  String get aiWordsYes => 'はい、送ります';

  @override
  String get aiWordsRow => 'AIへの質問';

  @override
  String get aiWordsRowLine =>
      'アシスタントに書いた内容と、週のメモに使う数字は、Anthropic社のAI「Claude」に送られます。名前は送られません。';

  @override
  String get perkListenTitle => '読む代わりに、聴く';

  @override
  String get perkListenLine => '今日の5枚と本を英語で朗読。画面がロックされていても。';

  @override
  String paywallFiveDiff(int n) {
    return '無料版では5枚のうち$n枚があなた向け。Astute+なら5枚すべて。';
  }

  @override
  String get paywallListenTitle => '5枚すべてを、\n毎日聴く。';

  @override
  String get paywallListenMark => '5枚すべて';

  @override
  String get paywallListenLine => '無料版はその日の1枚目だけ。Astute+なら5枚すべてと、本も。';

  @override
  String get paywallAskTitle => 'どのカードにも、\n解説を。';

  @override
  String get paywallAskMark => '解説を。';

  @override
  String get paywallAskLine => 'AIが答えます。やさしい言葉で、両面から、あなたの質問にも。';

  @override
  String get paywallBooksTitle => 'どの本も、\n15分で。';

  @override
  String get paywallBooksMark => '15分で。';

  @override
  String get paywallBooksLine => '無料版は今週の本。Astute+ならすべて、読んでも聴いても。';

  @override
  String get restoreShort => '復元';

  @override
  String get termsShort => '規約';

  @override
  String get privacyShort => 'プライバシー';

  @override
  String get playerOptions => 'その他';

  @override
  String get playerAtEnd => '最後まで';

  @override
  String get playerAtTheEnd => '最後に停止';

  @override
  String get playerQueue => 'リスト';

  @override
  String get playerUpNext => '次に再生';

  @override
  String get playerNothingNext => 'この後はありません';

  @override
  String playerItems(int n) {
    return '$n件';
  }

  @override
  String get playerAutoplay => '自動再生';

  @override
  String get playerPlayNow => '今すぐ再生';

  @override
  String get playerPlayNext => '次に再生';

  @override
  String get playerRemove => 'リストから外す';

  @override
  String get playerRestart => '最初から再生';

  @override
  String get playerQueueEmpty => '「次に再生」でレッスンを追加できます。';

  @override
  String get playerCourseEnds => 'コースはここまでです。';

  @override
  String get playerStarted => '途中まで';

  @override
  String get playerSleepTimer => 'スリープタイマー';

  @override
  String playerStopsIn(String time) {
    return 'あと$timeで停止';
  }

  @override
  String get playerSleepLine => '音声が小さくなって止まり、続きから聴けます。';

  @override
  String get playerSleepOff => 'オフ';

  @override
  String get playerSleepTurnOff => 'オフにする';

  @override
  String get playerMinUnit => '分';

  @override
  String get playerHourUnit => '時間';

  @override
  String playerMinutesSaid(int n) {
    return '$n分';
  }

  @override
  String get playerHourSaid => '1時間';

  @override
  String get playerEndLesson => 'このレッスンの最後';

  @override
  String get playerEndPart => 'このパートの最後';

  @override
  String get playerEndPartShort => '最後まで';

  @override
  String playerLessonIn(int n, String course) {
    return 'レッスン$n・$course';
  }

  @override
  String get courseInProgress => '受講中';

  @override
  String get cardHint => 'ヒント';

  @override
  String get recordShareTitle => '記録を共有';

  @override
  String get recordSharePrivate => '回答が見えるのはあなただけです';

  @override
  String get recordCardHead => 'わたしの記録';

  @override
  String recordSaid(String pct) {
    return '自信の度合い $pct';
  }

  @override
  String recordRight(String pct) {
    return '実際の正解率 $pct';
  }

  @override
  String recordEven(int n) {
    return '誤差$nポイント以内';
  }

  @override
  String recordOver(int n) {
    return '$nポイント自信過剰';
  }

  @override
  String recordUnder(int n) {
    return '$nポイント自信不足';
  }

  @override
  String recordCalls(int n) {
    return '回答$n件';
  }

  @override
  String recordMissing(String what) {
    return 'まだ苦手：$what';
  }

  @override
  String recordShareWords(String calls, int said, int right, String verdict) {
    return 'わたしの判断力、$callsで測定：\n\n自信の度合い $said%。\n実際の正解率 $right%。\n$verdict。\n\nあなたならどこまで近づける？';
  }

  @override
  String get notifyDailyName => '今日のカード';

  @override
  String get notifyDailyLine => '今日の5枚がそろったお知らせ。';

  @override
  String get notifyVoiceName => '音声レッスン';

  @override
  String get notifyVoiceLine => '再生中の内容と操作ボタン。';

  @override
  String get firstDaysTitle => '最初の数日';

  @override
  String get firstDaysBest => 'これまでのベストカード';

  @override
  String get firstOfferPlusLineAi =>
      '5枚すべてをあなたのために。すべてのコース、15分で読める本、そしてどのカードにもアシスタント。';

  @override
  String get skillsAskLine => '「探す」に、それに合うカードと本が並びます。いつでもプロフィールで変えられます。';

  @override
  String get sixthCourseFree => '最初のコースは無料。';

  @override
  String get settingsTitle => '設定';

  @override
  String pathChapterOf(int n, int total) {
    return '$total章中 第$n章';
  }

  @override
  String pathStepsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$nステップ',
    );
    return '$_temp0';
  }

  @override
  String pathMoreSteps(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'さらに$nステップ',
    );
    return '$_temp0';
  }

  @override
  String pathQuestionsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n問');
    return '$_temp0';
  }

  @override
  String get pathCheck => '力だめし';

  @override
  String get pathWalked => 'この道のりを歩き終えました。';

  @override
  String get pathFreeNote => 'どの道のりも、最初のステップは無料です。';

  @override
  String get pathOpenAll => 'すべての道のりを開く';

  @override
  String get pathStepDone => 'ステップ完了。';

  @override
  String get pathChapterDone => '章が終わりました。';

  @override
  String get pathBack => '道のりに戻る';

  @override
  String pathStepMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'このステップにあと$n枚',
    );
    return '$_temp0';
  }

  @override
  String get pathStepMoreLine => 'Astute+なら、どの道のりも最初から最後まであなたのもの。';

  @override
  String get pathCheckAll => 'すべて身についています。';

  @override
  String get pathCheckMost => 'ほとんど身についています。';

  @override
  String get pathCheckSome => '少し抜け落ちたところがあります。章を読み直して、別の問いに挑みましょう。';

  @override
  String get pathCheckAgain => '別の問いに挑む';

  @override
  String get yourPaths => 'あなたの道のり';

  @override
  String get everyPath => 'すべての道のり';

  @override
  String get booksAndCourses => '本とコース';

  @override
  String get craftingFive => '最初の5枚を選んでいます…';

  @override
  String get giftEndRight => '正解';

  @override
  String giftEndSubjects(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '分野');
    return '$_temp0';
  }

  @override
  String get giftLossBooks => '無料は今週の本と最初のコースだけ。ほかはAstute+専用です。';

  @override
  String get topTenTitle => 'Astuteのトップ10';

  @override
  String get topTenLine => '友だちに最初に見せたい10枚。';

  @override
  String get topTenLineMonday => '友だちに見せたい10枚。毎週月曜に入れ替わり。';

  @override
  String get topTenAllRead => '10枚すべて読了。';

  @override
  String get topTenAllReadMonday => '10枚すべて読了。月曜に新しい10枚。';

  @override
  String dailyTomorrow(String what) {
    return '明日：$what';
  }

  @override
  String pathFirst(String step) {
    return 'まずは「$step」から。';
  }

  @override
  String get pathFirstLine =>
      '無料プランでは、前のステップを終えると次が開きます。Astute+なら、先のステップへ進めます。';

  @override
  String get pathSkipAhead => 'Astute+で先へ進む';

  @override
  String get booksOfTheWeek => '今週の本';

  @override
  String get booksNewMonday => '毎週月曜に入れ替え';

  @override
  String threeGotWrong(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$of人中$said人が不正解',
      zero: 'ほかの人も全員正解',
    );
    return '$_temp0';
  }

  @override
  String threeGotWrongToo(int wrong, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      wrong,
      locale: localeName,
      other: '$of人中$said人も不正解',
      zero: 'ほかの人は全員正解',
    );
    return '$_temp0';
  }

  @override
  String threeCloserThan(int beaten, String said, String of) {
    String _temp0 = intl.Intl.pluralLogic(
      beaten,
      locale: localeName,
      other: '$of人中$said人より近い予想',
      zero: 'ほかの人のほうが近い予想でした',
    );
    return '$_temp0';
  }

  @override
  String get threeAmongFirst => '今日は早い回答者のひとりです';

  @override
  String get widgetStreakTitle => '連続日数';

  @override
  String get nudgeAnswerTitle => '答えが出ました';

  @override
  String get trialEndEyebrow => '無料期間が終わりました';

  @override
  String courseNextIn(String subject) {
    return '$subjectの次のコース';
  }

  @override
  String get courseAnother => 'ほかのコースを選ぶ';

  @override
  String get pathLabel => '道のり';

  @override
  String chaptersCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '全$n章');
    return '$_temp0';
  }

  @override
  String pathStepOf(int at, int of) {
    return 'ステップ $at/$of';
  }

  @override
  String get pathNextStep => '次のステップ';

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
  String get startReadySilent => 'オフ';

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
  String get pathWhole => '道のりの全体';

  @override
  String get pathWhereYouAre => '今いる場所に戻る';

  @override
  String get pathNextTopic => '次のテーマ';

  @override
  String pathTopicOf(int n, int total) {
    return 'テーマ $n/$total';
  }

  @override
  String get lessonDraft => 'このレッスンはまだ執筆中です。';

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
