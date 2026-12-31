/// What a path has besides ten cards of a theme, a course and a chapter's
/// questions: something short to read, and things to do with the hands: join
/// what goes together, put things in their order, tell one kind from
/// another, guess a number, take a side, find what is wrong in a text, choose
/// what to say.
///
/// Each is written whole in the remote document (`remote/steps.json`,
/// docs/REMOTE.md), under the name a chapter calls it by (`step:price-names`):
/// a new one reaches every phone without a build. One this build cannot
/// read, of a kind it does not know or with a piece missing, is left out of
/// its chapter, and so is every one of them on a build older than these.
library;

import 'dart:math' as math;

import '../explore/blocks/core/daily_card_block.dart' show DailyItem, wordsOf;
import '../remote/remote.dart';
import '../remote/remote_pages.dart';
import 'act_icon.dart' show kStepSigns;
import 'story.dart';

/// Something a step has the reader read or do.
sealed class PathAct {
  const PathAct({required this.id, required this.title, required this.ask});

  final String id;

  /// Its name in the chapter, in the reader's language.
  final String title;

  /// The line it opens on, and what the step before it ends on.
  final String ask;

  /// How many things there are in it, and how long they take.
  int get count;
  int get seconds;

  /// Its kind, as the document writes it.
  String get kind;

  /// The sign it goes by in its chapter (act_icon.dart).
  String get sign => kind;

  /// Whether how it went is told at its end ("5 of 6 right"), and of how many.
  bool get scored => true;
  int get outOf => count;

  int get minutes => math.max(1, (seconds / 60).round());
}

/// A step that is told, a screen at a time, with what it asks on the way
/// (story.dart): written screen by screen, or as the pages of a short read.
class StoryAct extends PathAct {
  const StoryAct({
    required super.id,
    required super.title,
    required super.ask,
    required this.screens,
    this.kind = 'story',
  });

  final List<StoryScreen> screens;

  @override
  final String kind;
  @override
  String get sign => 'read';
  @override
  int get count => screens.length;
  @override
  bool get scored => outOf > 0;
  @override
  int get outOf => screens.where((s) => s.ask != null).length;
  @override
  int get seconds => screens.fold(0, (sum, s) => sum + s.seconds);
}

/// Two things that go together, and why.
typedef MatchPair = ({String left, String right, String? why});

/// Two columns, and the reader joins what goes together.
class MatchAct extends PathAct {
  const MatchAct({
    required super.id,
    required super.title,
    required super.ask,
    required this.pairs,
  });

  final List<MatchPair> pairs;

  @override
  String get kind => 'match';
  @override
  int get count => pairs.length;
  @override
  int get seconds => pairs.length * 16;
}

/// A thing in its place, and what its place is told by ("1969").
typedef OrderItem = ({String text, String? value});

/// Things to put in their order, from the first to the last.
class OrderAct extends PathAct {
  const OrderAct({
    required super.id,
    required super.title,
    required super.ask,
    required this.items,
    required this.from,
    required this.to,
    required this.why,
  });

  final List<OrderItem> items;

  /// What the top is and what the bottom is: "Oldest", "Newest".
  final String from, to;
  final String why;

  @override
  String get kind => 'order';
  @override
  int get count => items.length;
  @override
  int get seconds => 25 + items.length * 11;
}

/// A thing that is of one side or of the other, and why.
typedef SortItem = ({String text, int side, String why});

/// Things to throw to the side they belong to.
class SortAct extends PathAct {
  const SortAct({
    required super.id,
    required super.title,
    required super.ask,
    required this.sides,
    required this.items,
  });

  /// The left one and the right one.
  final List<String> sides;
  final List<SortItem> items;

  @override
  String get kind => 'sort';
  @override
  int get count => items.length;
  @override
  int get seconds => items.length * 14;
}

/// Numbers to guess on a line, as the day's are (daily_card_play.dart).
class GuessAct extends PathAct {
  const GuessAct({
    required super.id,
    required super.title,
    required super.ask,
    required this.items,
  });

  final List<DailyItem> items;

  @override
  String get kind => 'guess';
  @override
  int get count => items.length;
  @override
  int get seconds => items.length * 28;
  @override
  bool get scored => false;
}

/// Claims to take a side on, as the day's are (daily_card_stance.dart).
class SideAct extends PathAct {
  const SideAct({
    required super.id,
    required super.title,
    required super.ask,
    required this.items,
  });

  final List<DailyItem> items;

  @override
  String get kind => 'side';
  @override
  int get count => items.length;
  @override
  int get seconds => items.length * 75;
  @override
  bool get scored => false;
}

/// What a text to look into is: its paper is laid out as the thing itself.
enum SpotLook { ad, mail, post, news, letter }

/// Words of the text that give it away, and why.
typedef SpotMark = ({String words, String why});

/// A text with something wrong in it, to be found with a finger.
class SpotAct extends PathAct {
  const SpotAct({
    required super.id,
    required super.title,
    required super.ask,
    required this.look,
    required this.from,
    required this.head,
    required this.lines,
    required this.marks,
  });

  final SpotLook look;

  /// Who it is from, and what stands large over it.
  final String? from, head;

  /// Its paragraphs.
  final List<String> lines;

  /// What there is to find, in the order it is written.
  final List<SpotMark> marks;

  @override
  String get kind => 'spot';
  @override
  int get count => marks.length;
  @override
  int get seconds => 30 + marks.length * 14;
}

/// Something that could be answered, whether it is the best of them, and
/// what comes of it.
typedef TalkReply = ({String text, bool best, String then});

/// What the other person says, and the replies to choose from.
typedef TalkTurn = ({String says, List<TalkReply> replies});

/// A talk to practise: a scene, and what to say at each turn of it.
class TalkAct extends PathAct {
  const TalkAct({
    required super.id,
    required super.title,
    required super.ask,
    required this.who,
    required this.turns,
  });

  /// Who the reader is talking to: "Your flatmate".
  final String who;
  final List<TalkTurn> turns;

  @override
  String get kind => 'talk';
  @override
  int get count => turns.length;
  @override
  int get seconds => turns.length * 26;
}

// ── Reading the document ───────────────────────────────────────────────

/// The step the document keeps under [id], in [language], or null where it
/// has none this build can take. The document's own, or the build's where
/// the one on the server is broken.
PathAct? actById(String id, String language) {
  final RemoteConfig config = Remote.config;
  if (!identical(config, _readFrom)) {
    _read.clear();
    _readFrom = config;
  }
  return _read.putIfAbsent((id, language), () {
    for (final RemoteConfig c in {config, Remote.embedded}) {
      final Object? all = c.part('steps')['steps'];
      final PathAct? act = all is Map ? readAct(id, all[id], language) : null;
      if (act != null) return act;
    }
    return null;
  });
}

/// The questions the document has for the end of [chapter] (`asks` of
/// `remote/steps.json`), in [language]: its own, or the build's where the
/// server's has none that can be asked. A chapter in two paths has the same.
List<StoryAsk> asksOf(String chapter, String language) {
  final RemoteConfig config = Remote.config;
  if (!identical(config, _askedFrom)) {
    _asked.clear();
    _askedFrom = config;
  }
  return _asked.putIfAbsent((chapter, language), () {
    for (final RemoteConfig c in {config, Remote.embedded}) {
      final Object? all = c.part('steps')['asks'];
      if (all is! Map || all[chapter] is! List) continue;
      final List<StoryAsk> asks = [
        for (final Object? one in all[chapter]! as List<Object?>)
          ?readAsk(one, language),
      ];
      if (asks.isNotEmpty) return asks;
    }
    return const [];
  });
}

/// [count] of the questions [chapter] has of its own, as a step to be played:
/// the first ones the first time, and at each [turn] after it others.
StoryAct askedAct(
  String chapter,
  String language, {
  required String title,
  required int count,
  int turn = 0,
}) {
  final List<StoryAsk> all = asksOf(chapter, language);
  final int n = math.min(count, all.length);
  return StoryAct(
    id: chapter,
    title: title,
    ask: all.first.question,
    kind: 'check',
    screens: [
      for (int i = 0; i < n; i++)
        StoryScreen(ask: all[(turn * n + i) % all.length]),
    ],
  );
}

final Map<(String, String), List<StoryAsk>> _asked = {};
RemoteConfig? _askedFrom;

/// The steps read so far, from the document they were read in: a chapter's
/// rows ask for theirs on every frame.
final Map<(String, String), PathAct?> _read = {};
RemoteConfig? _readFrom;

/// What the steps say of themselves, whatever is in them ("Lock it in"), in
/// [language]: the document's own words under [key], the build's document's,
/// or [fallback].
String actWord(String key, String language, String fallback) {
  for (final RemoteConfig c in {Remote.config, Remote.embedded}) {
    final Object? all = c.part('steps')['words'];
    if (all is Map) {
      if (wordsOf(all[key], language) case final String said) return said;
    }
  }
  return fallback;
}

/// [raw], a step as the document writes it, or null for anything this build
/// cannot take whole.
PathAct? readAct(String id, Object? raw, String language) {
  if (raw is! Map) return null;
  String? say(Object? what) => wordsOf(what, language);
  final String? title = say(raw['title']), ask = say(raw['ask']);
  if (title == null || ask == null) return null;
  List<T>? all<T extends Object>(
    String field,
    int least,
    T? Function(Object? one) read,
  ) {
    final Object? list = raw[field];
    if (list is! List) return null;
    final List<T> out = [for (final Object? one in list) ?read(one)];
    return out.length == list.length && out.length >= least ? out : null;
  }

  // A row of values, as `["left", "right", "why"]`.
  Object? at(Object? row, int i) =>
      row is List && i < row.length ? row[i] : null;

  switch (raw['kind']) {
    case 'story':
      final List<StoryScreen>? screens = readScreens(raw['screens'], language);
      return screens == null
          ? null
          : StoryAct(id: id, title: title, ask: ask, screens: screens);
    case 'read':
      final List<StoryScreen>? screens = readPages(raw, language);
      return screens == null
          ? null
          : StoryAct(
              id: id,
              title: title,
              ask: ask,
              screens: screens,
              kind: 'read',
            );
    case 'match':
      final List<MatchPair>? pairs = all('pairs', 3, (one) {
        final String? left = say(at(one, 0)), right = say(at(one, 1));
        return left == null || right == null
            ? null
            : (left: left, right: right, why: say(at(one, 2)));
      });
      return pairs == null
          ? null
          : MatchAct(id: id, title: title, ask: ask, pairs: pairs);
    case 'order':
      final List<OrderItem>? items = all('items', 3, (one) {
        final String? text = say(at(one, 0));
        return text == null ? null : (text: text, value: say(at(one, 1)));
      });
      final String? from = say(raw['from']), to = say(raw['to']);
      final String? why = say(raw['why']);
      return items == null || from == null || to == null || why == null
          ? null
          : OrderAct(
              id: id,
              title: title,
              ask: ask,
              items: items,
              from: from,
              to: to,
              why: why,
            );
    case 'sort':
      final List<String>? sides = all('sides', 2, say);
      final List<SortItem>? items = all('items', 3, (one) {
        final String? text = say(at(one, 0)), why = say(at(one, 2));
        final Object? side = at(one, 1);
        return text == null || why == null || (side != 0 && side != 1)
            ? null
            : (text: text, side: side! as int, why: why);
      });
      return sides == null || sides.length != 2 || items == null
          ? null
          : SortAct(id: id, title: title, ask: ask, sides: sides, items: items);
    case 'guess':
      final List<DailyItem>? items = _items(raw, 'estimate', language);
      return items == null
          ? null
          : GuessAct(id: id, title: title, ask: ask, items: items);
    case 'side':
      final List<DailyItem>? items = _items(raw, 'claim', language);
      return items == null
          ? null
          : SideAct(id: id, title: title, ask: ask, items: items);
    case 'spot':
      final List<String>? lines = all('lines', 1, say);
      final List<SpotMark>? marks = all('marks', 2, (one) {
        final String? words = say(at(one, 0)), why = say(at(one, 1));
        return words == null || why == null ? null : (words: words, why: why);
      });
      final SpotLook? look = SpotLook.values.asNameMap()[raw['look']];
      final String? head = say(raw['head']);
      if (lines == null || marks == null || look == null) return null;
      // What there is to find has to be in it.
      final String whole = [?head, ...lines].join('\n');
      if (!marks.every((m) => whole.contains(m.words))) return null;
      return SpotAct(
        id: id,
        title: title,
        ask: ask,
        look: look,
        from: say(raw['from']),
        head: head,
        lines: lines,
        marks: marks,
      );
    case 'talk':
      final String? who = say(raw['who']);
      final List<TalkTurn>? turns = all('turns', 1, (one) {
        if (one is! Map) return null;
        final String? says = say(one['says']);
        final Object? list = one['replies'];
        if (says == null || list is! List) return null;
        final List<TalkReply> replies = [
          for (final Object? r in list)
            if ((say(at(r, 0)), say(at(r, 2))) case (
              final String text,
              final String then,
            ))
              (text: text, best: at(r, 1) == 1, then: then),
        ];
        return replies.length != list.length ||
                replies.length < 2 ||
                replies.length > 4 ||
                !replies.any((r) => r.best)
            ? null
            : (says: says, replies: replies);
      });
      return who == null || turns == null
          ? null
          : TalkAct(id: id, title: title, ask: ask, who: who, turns: turns);
    case 'page':
      final Object? page = raw['page'], count = raw['count'];
      final Object? minutes = raw['minutes'], sign = raw['sign'];
      if (page is! String || !RemotePages.now.containsKey(page)) return null;
      return PageAct(
        id: id,
        title: title,
        ask: ask,
        page: page,
        says: say(raw['says']),
        count: count is int && count > 0 ? count : 1,
        seconds: ((minutes is num && minutes > 0 ? minutes : 2) * 60).round(),
        scored: raw['scored'] == true,
        sign: sign is String && kStepSigns.containsKey(sign) ? sign : 'page',
      );
    default:
      return null;
  }
}

/// A page of ours (lib/remote/remote_pages.dart) that is the whole step:
/// whatever the build has no kind for, drawn and played by the page itself,
/// which says how far the reader is and when it is done (`at` and `done`,
/// docs/cards/kit/astute-bridge.js).
class PageAct extends PathAct {
  const PageAct({
    required super.id,
    required super.title,
    required super.ask,
    required this.page,
    required this.count,
    required this.seconds,
    this.says,
    this.scored = false,
    this.sign = 'page',
  });

  /// Its id in the document's `pages`.
  final String page;

  /// What it has the reader do, in a word or two; null, the document's own
  /// word for a page.
  final String? says;

  @override
  final int count;
  @override
  final int seconds;
  @override
  final bool scored;
  @override
  final String sign;

  @override
  String get kind => 'page';
}

List<DailyItem>? _items(
  Map<Object?, Object?> raw,
  String kind,
  String language,
) {
  final Object? list = raw['items'];
  if (list is! List || list.isEmpty) return null;
  final List<DailyItem> out = [
    for (final Object? one in list)
      if (one is Map<String, Object?>)
        if (DailyItem(one, language) case final DailyItem item
            when item.fits(kind))
          item,
  ];
  return out.length == list.length ? out : null;
}
