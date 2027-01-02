/// What the reader has said in the start so far, where they are in it, and
/// what each answer does to the app at once (lib/start/start_flow.dart).
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../analytics.dart';
import '../data/books.dart';
import '../data/pill_bank.dart';
import '../data/reader_profile.dart' show kLovesMost;
import '../data/skills.dart' show Skill;
import '../data/topics.dart';
import '../models/pill.dart';
import '../screens/crafting_screen.dart' show CraftingScreen;
import '../screens/mix_screen.dart' show MixSubject, kMixSubjects;
import '../screens/paywall_screen.dart' show trialOfferDue;
import '../state/app_state.dart';
import '../state/gift.dart';
import '../state/personal_answers.dart';
import '../sync/account.dart';
import 'start_remote.dart';

/// The pages, by the names the server knows them by ([kStartPages]).
enum StartPage {
  why(asks: true),
  three(asks: true),
  level(asks: true),
  cards(asks: true),
  kept(asks: true),
  book(asks: true),
  skills(asks: true),
  brake(asks: true),

  /// Why it works: it asks nothing, and is counted with the questions it
  /// stands among.
  proof(asks: true),
  minutes(asks: true),
  when(asks: true),

  /// How the reader found the app.
  found(asks: true),
  goal(asks: true),

  /// The goal held to its end: only ever come to from there.
  promised,

  /// The first five being chosen, a light round the whole screen: only ever
  /// come to on the way to what they make.
  making,
  ready,
  save,
  offer,

  /// The new reader's gift: only ever come to from the offer declined, or in
  /// its place.
  gift;

  const StartPage({this.asks = false});

  /// Whether it asks something of the reader: the ones the dots at the top
  /// count.
  final bool asks;
}

class StartModel extends ChangeNotifier {
  StartModel(this.app, {this.account}) {
    loved = [...app.lovedTopics];
    final Set<String> offered = {
      for (final Skill s in startSkills(app.remoteHere)) s.name,
    };
    skills = [...app.skills.where(offered.contains)];
    _otherSkills = [...app.skills.where((k) => !offered.contains(k))];
    for (final MapEntry(:key, :value) in app.topicLevels.entries) {
      if (loved.contains(key)) levels[key] = value;
    }
    final PersonalAnswers said = PersonalAnswers.current;
    why = said.why;
    brake = said.brake;
    _minutes = said.minutes;
    found = said.found;
    when = said.when ?? ReadWhen.evening;
    goal = said.goal ?? kDefaultStreakGoal;
    pages = _pages();
  }

  final AppState app;
  final Account? account;

  // ── What was said ────────────────────────────────────────────────────

  LearnWhy? why;

  /// The subjects loved, in the order picked.
  List<String> loved = [];

  /// How much is known of each, 0 to 2; one not said is in the middle.
  final Map<String, int> levels = {};
  String? book;
  List<String> skills = [];

  /// Skills the reader has already that this page does not offer: kept.
  List<String> _otherSkills = const [];

  /// The skill picked last, for what is said of it.
  String? lastSkill;
  Brake? brake;
  ReadWhen when = ReadWhen.evening;

  /// How long a day they have: two minutes for who said they are short on
  /// time, and five until they say otherwise.
  int get minutes => _minutes ?? (brake == Brake.time ? 2 : 5);
  int? _minutes;

  /// The minutes a day the later pages speak of: two where it was not asked.
  int get daily => pages.contains(StartPage.minutes) ? minutes : 2;

  /// The new things of one day in them: the five, an idea from a book, a
  /// lesson.
  int get things => daily >= 10
      ? 7
      : daily >= 5
      ? 6
      : 5;

  /// How they found the app.
  FoundBy? found;

  /// Whether the reminder was turned on; null while it was not asked.
  bool? reminded;
  int goal = kDefaultStreakGoal;

  /// Whether the goal was held to its end.
  bool promised = false;

  /// How long the real cards took, in seconds.
  int seconds = 0;

  /// Whether the reader's start has been put together: it is not made twice.
  bool made = false;

  /// How many are loved: three, or as many as the server lets.
  int get lovesMost => kLovesMost.value.clamp(1, 3);

  /// The cards of today's five already read here.
  List<Pill> get read =>
      app.todaysDeck.take(app.todayIndex).take(kStartCards.value).toList();

  /// The cards of today's five the reader plays here.
  List<Pill> get playing => app.todaysDeck.take(kStartCards.value).toList();

  MixSubject? subject(String key) =>
      kMixSubjects.where((s) => s.key == key).firstOrNull;

  // ── Where the reader is ──────────────────────────────────────────────

  late final List<StartPage> pages;
  StartPage page = StartPage.why;

  /// Whether the reader's app is in another language than its cards, which
  /// are in English for now: [StartFlow] says so as it starts.
  bool inEnglish = false;

  /// The reason a page is passed over: nothing to show this reader.
  bool stands(StartPage p) => switch (p) {
    StartPage.level => loved.isNotEmpty,
    StartPage.cards =>
      app.todaysDeck.length >= kStartCards.value &&
          app.todayIndex < kStartCards.value,
    StartPage.kept => read.isNotEmpty,
    StartPage.book => books.length >= 3,
    StartPage.promised => promised,
    StartPage.making => !made && CraftingScreen.on,
    StartPage.save => canSave,
    StartPage.offer => trialOfferDue(app),
    StartPage.gift => giftDue(app),
    _ => true,
  };

  /// Whether an account can be made here, and there is none yet.
  bool get canSave =>
      account != null && account!.canSignIn && !account!.signedInForReal;

  static List<StartPage> _pages() {
    final List<StartPage> out = [];
    for (final String name in kStartPages.value) {
      final StartPage? p = StartPage.values
          .where((p) => p.name == name)
          .firstOrNull;
      if (p == null) continue;
      if (p == StartPage.ready) out.add(StartPage.making);
      out.add(p);
      if (p == StartPage.goal) out.add(StartPage.promised);
      if (p == StartPage.offer) out.add(StartPage.gift);
    }
    // The gift stands where the offer would, where the server asks for no
    // offer page at all.
    if (!out.contains(StartPage.gift)) out.add(StartPage.gift);
    return out;
  }

  /// The pages that ask something, in order: a dot each.
  late final List<StartPage> asking = [
    for (final StartPage p in pages)
      if (p.asks) p,
  ];

  /// The first page there is to show, or null for none at all.
  StartPage? get first => pages.where(stands).firstOrNull;

  /// The page after [p].
  StartPage? after(StartPage p) {
    for (int i = pages.indexOf(p) + 1; i < pages.length; i++) {
      if (stands(pages[i])) return pages[i];
    }
    return null;
  }

  /// The page to go back to: never the promise, which is only ever the end
  /// of the one before, nor the five being chosen, nor cards already played.
  StartPage? before(StartPage p) {
    for (int i = pages.indexOf(p) - 1; i >= 0; i--) {
      if (pages[i] == StartPage.promised || pages[i] == StartPage.making) {
        continue;
      }
      if (stands(pages[i])) return pages[i];
    }
    return null;
  }

  void go(StartPage to) {
    page = to;
    notifyListeners();
  }

  void touch() => notifyListeners();

  // ── What each answer does ────────────────────────────────────────────

  void sayWhy(LearnWhy w) {
    why = w;
    notifyListeners();
  }

  /// A subject taken or let go. False when there is no room for another.
  bool toggleLoved(String key) {
    if (loved.contains(key)) {
      loved = [
        for (final String k in loved)
          if (k != key) k,
      ];
    } else {
      if (loved.length >= lovesMost) return false;
      loved = [...loved, key];
    }
    notifyListeners();
    return true;
  }

  int levelOf(String key) => levels[key] ?? 1;

  void sayLevel(String key, int level) {
    levels[key] = level;
    notifyListeners();
  }

  void pickBook(String id) {
    book = book == id ? null : id;
    notifyListeners();
  }

  bool toggleSkill(String key) {
    if (skills.contains(key)) {
      skills = [
        for (final String k in skills)
          if (k != key) k,
      ];
      if (lastSkill == key) lastSkill = skills.lastOrNull;
    } else {
      if (skills.length >= kStartSkillsMost.value) return false;
      skills = [...skills, key];
      lastSkill = key;
    }
    notifyListeners();
    return true;
  }

  void sayBrake(Brake b) {
    brake = b;
    notifyListeners();
  }

  /// How many times an hour was touched: each brings its notification down
  /// (start_rhythm.dart), and until one is, none is picked.
  int whenSaid = 0;

  void sayWhen(ReadWhen w) {
    when = w;
    whenSaid++;
    notifyListeners();
  }

  void sayMinutes(int m) {
    _minutes = m;
    notifyListeners();
  }

  void sayFound(FoundBy f) {
    found = f;
    notifyListeners();
  }

  void sayGoal(int g) {
    goal = g;
    notifyListeners();
  }

  /// The hour the reminder would come at: the reader's own where they have
  /// picked one already, and the one their time of day stands for otherwise.
  String get at =>
      app.notifyTimeChosen ? app.notifyTime : PersonalAnswers.timeOf(when);

  /// Keeps what [p] asked, as the reader goes on from it.
  Future<void> keep(StartPage p) async {
    switch (p) {
      case StartPage.why:
        if (why case final LearnWhy w) await PersonalAnswers.say(app, why: w);
      case StartPage.three:
        await app.setLoved(loved);
        levels.removeWhere((k, _) => !loved.contains(k));
      case StartPage.level:
        await app.setTopicLevels({for (final String k in loved) k: levelOf(k)});
      case StartPage.book:
        if (book case final String id when !app.onBookList(id)) {
          await app.toggleBookList(id);
        }
      case StartPage.skills:
        await app.setSkills([...skills, ..._otherSkills]);
      case StartPage.brake:
        if (brake case final Brake b) await PersonalAnswers.say(app, brake: b);
      case StartPage.minutes:
        await PersonalAnswers.say(app, minutes: minutes);
      case StartPage.when:
        await PersonalAnswers.say(app, when: when);
      case StartPage.found:
        if (found case final FoundBy f) {
          await PersonalAnswers.say(app, found: f);
        }
      case StartPage.goal:
        await PersonalAnswers.say(app, goal: goal);
      default:
        break;
    }
  }

  /// [p] passed over.
  void skipped(StartPage p) =>
      Analytics.capture('onboarding skipped', {'page': p.name});

  // ── What is shown ────────────────────────────────────────────────────

  List<CardBook>? _books;
  List<String>? _booksFor;

  /// The covers of the book's page: two of each subject loved, in turn, and
  /// the others to fill, in the server's order ([kStartBookIds]), then the
  /// week's.
  List<CardBook> get books {
    if (_books != null && listEquals(_booksFor, loved)) return _books!;
    _booksFor = [...loved];
    final Map<String, CardBook> all = {
      for (final CardBook b in booksOf(PillBank.live, today: app.today))
        b.id: b,
    };
    final List<String> order = [
      for (final String id in kStartBookIds.value)
        if (all.containsKey(id)) id,
    ];
    final List<CardBook> out = [];
    void add(String id) {
      final CardBook b = all[id]!;
      if (!out.contains(b)) out.add(b);
    }

    List<String> of(String key) => [
      for (final String id in order)
        if (topicKeyForName(all[id]!.first.topic) == key) id,
      for (final String id in all.keys)
        if (!order.contains(id) && topicKeyForName(all[id]!.first.topic) == key)
          id,
    ];
    for (int turn = 0; turn < 2; turn++) {
      for (final String key in loved) {
        final List<String> mine = of(key);
        if (mine.length > turn) add(mine[turn]);
      }
    }
    for (final String id in [...order, ...all.keys]) {
      if (out.length >= kStartBooks.value) break;
      add(id);
    }
    final int most = kStartBooks.value;
    final List<CardBook> shown = out.take(most).toList();
    // Whole rows of three only.
    return _books = shown.take(shown.length - shown.length % 3).toList();
  }

  CardBook? get picked => books.where((b) => b.id == book).firstOrNull;

  /// The book the reader's start shows: theirs, or the first of their
  /// subjects'.
  CardBook? get startBook => picked ?? books.firstOrNull;
}
