/// The one large card of the day on Explore: a person, a number, a question
/// to take a side on, a hard question or a true story, each a picture and a
/// few words, one a day.
///
/// No two days are drawn alike (the section's `look`): a person's portrait
/// is a card, a claim has a scale to stand on (daily_card_stance.dart), a
/// number stands alone on the page (`open`), hard cards and stories are a row to swipe (`row`).
///
/// Everything it says comes from the document (remote/explore.json): the
/// section's `kind` says which of the five it draws, its `audience` which
/// weekdays it is met on, and its `items` what it shows, one after the
/// other from `start`, a new one each week (`"per": "week"`) or each time
/// the section comes round (`"per": "turn"`, the default). After the last
/// the first is back. An item whose card is not in the bank is passed over,
/// and one this build cannot read. The pictures are the site's
/// (web/cards/daily/), fetched once and kept on the phone; the diamond is
/// the app's own (assets/daily/).
library;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../../data/pill_bank.dart';
import '../../../data/topics.dart' show inkOn;
import '../../../l10n/l10n.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../remote/remote.dart';
import '../../../theme.dart';
import '../../../widgets/explore/explore_engine.dart'
    show exploreSections, isReplaced;
import '../../../widgets/explore/parts.dart' show SideRow;
import '../../../widgets/explore/poster_card.dart';
import '../../../widgets/explore/section_look.dart' show colourOf;
import '../../catalogue.dart' show kExploreBlocks;
import '../../explore_block.dart';
import '../bets/bet_host.dart';
import 'shelves.dart';
import 'daily_card_art.dart';
import 'daily_card_page.dart';
import 'daily_card_line.dart';
import 'daily_card_play.dart';
import 'daily_card_poll.dart';
import 'daily_card_rows.dart';
import 'daily_card_stance.dart';
import 'layout.dart';

/// How tall the card stands, in points, on a phone at the usual text size.
const RemoteNumber kDailyHeight = RemoteNumber(
  'daily.height',
  fallback: 512,
  min: 420,
  max: 640,
);

/// The size of its headline, in points.
const RemoteNumber kDailyTitle = RemoteNumber(
  'daily.title',
  fallback: 30,
  min: 24,
  max: 40,
);

/// Whether its pictures move: 1 as built, 0 stands them still.
const RemoteNumber kDailyMotion = RemoteNumber(
  'daily.motion',
  fallback: 1,
  min: 0,
  max: 1,
);

/// Whether the day's name stands level with the card's (TUESDAY), as a
/// paper dates its front: the thing is that day's, and another one comes
/// tomorrow.
const RemoteFlag kDailyWeekday = RemoteFlag('daily.weekday', fallback: true);

/// How tall the drawn cards of a [DailyDrawnBlock] stand.
const RemoteNumber kDailyDrawn = RemoteNumber(
  'daily.drawn',
  fallback: 408,
  min: 300,
  max: 520,
);

/// Whether a line under it says what tomorrow's is.
const RemoteFlag kDailyTomorrow = RemoteFlag('daily.tomorrow', fallback: true);

/// What the block draws.
const Set<String> kDailyKinds = {
  'person',
  'number',
  'side',
  'hard',
  'story',
  'estimate',
  'poll',
};

/// Which of [count] things is shown on [today]: the week's, counted from
/// the Monday of [start], or, a turn at a time, one for each day of
/// [weekdays] that came round since; [step] on at each, for a row of them. Never negative, so a phone whose clock
/// is before [start] still shows one.
int dailyTurn(
  DateTime today, {
  required DateTime start,
  required int count,
  List<int> weekdays = const [],
  bool weekly = false,
  int step = 1,
}) {
  if (count <= 0) return 0;
  final DateTime day = DateTime.utc(today.year, today.month, today.day);
  final DateTime from = DateTime.utc(
    start.year,
    start.month,
    start.day,
  ).subtract(Duration(days: start.weekday - 1));
  final int days = day.difference(from).inDays;
  final int week = (days / 7).floor();
  if (weekly) return week * step % count;
  if (weekdays.isEmpty) return days * step % count;
  final List<int> on = [...weekdays.toSet()]..sort();
  final int before = on.where((d) => d < day.weekday).length;
  return (week * on.length + before) * step % count;
}

/// The weekdays an audience names, wherever in it they stand.
List<int> weekdaysOf(Object? audience) {
  if (audience is List) {
    for (final Object? a in audience) {
      final List<int> on = weekdaysOf(a);
      if (on.isNotEmpty) return on;
    }
  }
  if (audience is! Map) return const [];
  final Object? own = audience['weekdays'];
  if (own is List) return own.whereType<int>().toList();
  return weekdaysOf(audience['all']);
}

/// One thing the card shows, read from the document.
class DailyItem {
  const DailyItem(this.json, this.language, [this.pill]);

  final Map<String, Object?> json;
  final String language;

  /// The card of the bank it stands on, where it has one.
  final Pill? pill;

  /// Where across its picture to look, -1 to 1.
  double get focus => switch (json['focus']) {
    final num at => at / 100,
    _ => 0,
  };

  /// What it is kept by, once played: its card, or an id of its own, which
  /// outlives a question put in other words.
  String get id =>
      (json['card'] ?? json['id'] ?? text('question') ?? '').toString();

  /// The name the server counts what is said on it by (functions/src/says.ts):
  /// its card, or an id of its own; null for a thing with neither.
  String? get sayId => switch (json['card'] ?? json['id']) {
    final String name when _name.hasMatch(name) => name,
    _ => null,
  };
  static final RegExp _name = RegExp(r'^[a-z0-9_-]{1,64}$');

  double? number(String field) => switch (json[field]) {
    final num n => n.toDouble(),
    _ => null,
  };

  String? text(String field) => wordsOf(json[field], language);
  Color colour(String field, Color fallback) =>
      colourOf(json[field]) ?? fallback;

  List<String> get story => [
    if (json['story'] case final List<Object?> all)
      for (final Object? p in all) ?wordsOf(p, language),
  ];

  /// The answers to pick from, on a question with a few; none when one of
  /// them says nothing.
  List<String> get options {
    if (json['options'] case final List<Object?> all) {
      final List<String> said = [
        for (final Object? o in all) ?wordsOf(o, language),
      ];
      if (said.length == all.length) return said;
    }
    return const [];
  }

  /// Which of [options] is right, counted from 0 as on the cards; null on a
  /// poll, or while the answer is not known.
  int? get correct => switch (json['correct']) {
    final int at when at >= 0 && at < options.length => at,
    _ => null,
  };

  /// A drawing of its own, an SVG written out.
  String? get art => switch (json['art']) {
    final String svg when svg.startsWith('<svg') => svg,
    _ => null,
  };

  /// The day its answer is told, where it has one of its own.
  DateTime? get reveal => switch (json['reveal']) {
    final String day => DateTime.tryParse(day),
    _ => null,
  };

  /// Whether it says all that [kind] draws.
  bool fits(String kind) => switch (kind) {
    'person' =>
      text('name') != null &&
          text('line') != null &&
          text('image') != null &&
          story.isNotEmpty,
    'number' => pill != null && text('figure') != null && text('line') != null,
    'side' => pill != null && text('question') != null && sides.length == 2,
    // The same without a card: a claim of a path (lib/paths/acts.dart).
    'claim' => text('question') != null && sides.length == 2,
    'estimate' =>
      text('question') != null &&
          text('line') != null &&
          number('value') != null &&
          (number('high') ?? 100) > (number('low') ?? 0),
    'poll' =>
      text('question') != null &&
          options.length >= 2 &&
          options.length <= 5 &&
          (json['correct'] == null || correct != null),
    'hard' || 'story' => pill != null && text('question') != null,
    'drawn' => pill != null && PosterCard.fits(pill!),
    _ => false,
  };

  /// The two sides of a question: what each button says, and the best that
  /// can be said for it.
  List<({String label, String title, String text})> get sides => [
    if (json['sides'] case final List<Object?> all)
      for (final Object? s in all)
        if (s is Map)
          if (wordsOf(s['label'], language) case final String label)
            if (wordsOf(s['title'], language) case final String title)
              if (wordsOf(s['text'], language) case final String text)
                (label: label, title: title, text: text),
  ];
}

/// Words written per language, or once for all: the reader's, or English.
String? wordsOf(Object? raw, String language) {
  if (raw is String) return raw.isEmpty ? null : raw;
  if (raw is! Map) return null;
  final Object? own = raw[language] ?? raw['en'];
  return own is String && own.isNotEmpty ? own : null;
}

/// The day [section]'s items are counted from.
DateTime dailyStart(ExploreSection section) =>
    DateTime.tryParse(section.get<String>('start') ?? '') ??
    DateTime(2026, 12, 28);

/// The day's item of [section], or null when it has none this build draws.
DailyItem? dailyItemOf(
  ExploreSection section,
  DateTime today,
  String language,
) {
  final String? kind = section.get<String>('kind');
  final List<Object?>? raw = section.get<List<Object?>>('items');
  if (kind == null || raw == null || raw.isEmpty) return null;
  final int at = dailyTurn(
    today,
    start: dailyStart(section),
    count: raw.length,
    weekdays: weekdaysOf(section.audience),
    weekly: section.json['per'] == 'week',
  );
  for (int i = 0; i < raw.length; i++) {
    final Object? one = raw[(at + i) % raw.length];
    if (one is! Map<String, Object?>) continue;
    final Object? card = one['card'];
    final DailyItem item = DailyItem(
      one,
      language,
      card is String ? PillBank.byId(card) : null,
    );
    if (item.fits(kind)) return item;
  }
  return null;
}

class DailyCardBlock extends ExploreBlock with SectionLayout {
  const DailyCardBlock();

  @override
  String get name => 'daily-card';

  /// One thing for every reader: not a subject's.
  @override
  bool get onSubjectPages => false;

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    if (givesWay(section, host.app.today)) return null;
    final String? kind = section.get<String>('kind');
    final String? look = section.get<String>('look');
    if (look == 'row' && (kind == 'hard' || kind == 'story')) {
      final List<DailyItem> items = dailyRowOf(
        section,
        host.app.today,
        host.language,
        count: kDailyRow.value,
        // Not what is read by now: a card read stays in its place until
        // the page is dealt again.
        isRead: (p) => !ExploreShelves.of(host).unread(p),
      );
      if (items.isEmpty) return null;
      return _DayFrame(
        host: host,
        section: section,
        child: kind == 'hard'
            ? HardRow(host: host, section: section, items: items)
            : PosterRow(
                host: host,
                section: section,
                items: items,
                onOpen: (context, item) => DailyCard(
                  host: host,
                  section: section,
                  item: item,
                  beside: items,
                )._open(context),
              ),
      );
    }
    if (kind == 'side') {
      // The order is the day's, whatever has been answered: a claim never
      // leaves from under the reader's finger.
      final List<DailyItem> items = dailyRowOf(
        section,
        host.app.today,
        host.language,
        count: kDailyClaims.value,
        isRead: (_) => false,
      );
      if (items.isEmpty) return null;
      final DailyCard card = DailyCard(
        host: host,
        section: section,
        item: items.first,
      );
      return _DayFrame(
        host: host,
        section: section,
        child: StanceRow(
          host: host,
          section: section,
          items: items,
          words: (
            slide: card._word('slide', 'Slide to where you stand'),
            places: [
              card._word('place1', 'I completely disagree'),
              card._word('place2', 'I mostly disagree'),
              card._word('place3', 'I see both sides'),
              card._word('place4', 'I mostly agree'),
              card._word('place5', 'I completely agree'),
            ],
            agree: card._word('agree', 'Agree'),
            disagree: card._word('disagree', 'Disagree'),
            before: card._word('forWord', 'The best case for'),
            against: card._word('againstWord', 'The best case against'),
            ask: card._word('askWord', 'Ask yourself'),
            next: card._word('next', 'Next question'),
            both: card._word('both', 'See both sides'),
            now: card._word('now', 'And now, where do you stand?'),
            moved: card._word('moved', 'You changed your mind'),
            lock: card._word('lock', 'Lock it in'),
            share: card._word('share', '{n} stand with you'),
            alone: card._word('alone', 'Nobody else stands here yet'),
            first: card._word('first', 'You’re among the first to say'),
          ),
        ),
      );
    }
    if (kind == 'estimate') {
      final List<DailyItem> items = dailyRowOf(
        section,
        host.app.today,
        host.language,
        count: kDailyGuesses.value,
        isRead: (_) => false,
      );
      if (items.isEmpty) return null;
      final DailyCard card = DailyCard(
        host: host,
        section: section,
        item: items.first,
      );
      final GuessWords guessWords = (
        slide: card._word('slide', 'Slide to your guess'),
        lock: card._word('lock', 'Lock it in'),
        said: card._word('said', 'You said {n}'),
        away: card._word('away', 'off by {n}'),
        exact: card._word('exact', 'Spot on'),
        closer: card._word('closer', 'Closer than {n} of people'),
        first: card._word('first', 'You’re among the first to guess'),
        next: card._word('next', 'Next question'),
      );
      return _DayFrame(
        host: host,
        section: section,
        child: PlayRow(
          height: kDailyGuess,
          items: items,
          resume: kDailyResume.on(host.app.remoteHere),
          itemBuilder: (item, next) => GuessCard(
            key: ValueKey('guess-${item.id}'),
            here: host.app.remoteHere,
            item: item,
            words: guessWords,
            onNext: next,
            onGuess: (at) => host.note(section, 'daily played', {
              'kind': 'estimate',
              'item': item.id,
              'guess': at,
              'value': item.number('value')!,
            }),
          ),
        ),
      );
    }
    if (kind == 'poll') {
      if (pollRowOf(section, host.app.today, host.language).isEmpty)
        return null;
      String word(String field, String fallback) =>
          section.text(field, host.language) ?? fallback;
      return _DayFrame(
        host: host,
        section: section,
        child: PollRow(
          host: host,
          section: section,
          words: (
            lock: word('lock', 'Lock it in'),
            next: word('next', 'Next question'),
            first: word('first', 'You’re among the first to answer'),
            many: word('many', '{n} have answered so far'),
            same: word('same', '{n} said the same'),
            got: word('got', 'You got it'),
            missed: word('missed', 'Not quite'),
            wrong: word('wrong', '{n} got it wrong'),
            wrongToo: word('wrongToo', '{n} got it wrong too'),
            later: word('later', 'The answer comes on {day}'),
            soon: word('soon', 'The answer is on its way'),
            back: word('back', 'The answer is in'),
            ask: word('ask', 'Ask a friend'),
          ),
        ),
      );
    }
    final DailyItem? item = dailyItemOf(section, host.app.today, host.language);
    if (item == null) return null;
    if (look == 'open' && kind == 'number') {
      final DailyCard card = DailyCard(
        host: host,
        section: section,
        item: item,
      );
      host.seen(section, item.pill!);
      return _DayFrame(
        host: host,
        section: section,
        child: Builder(
          builder: (context) => NumberOpen(
            item: item,
            tag: card._tag,
            button: card._word('button', 'See why'),
            onOpen: () => card._open(context),
          ),
        ),
      );
    }
    return _DayFrame(
      host: host,
      section: section,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: DailyCard(
              key: ValueKey('daily-${section.get<String>('kind')}'),
              host: host,
              section: section,
              item: item,
            ),
          ),
        ),
      ),
    );
  }
}

/// Whether [section] leaves [day] to a block this build knows: its
/// `givesWay` names the block (`to`) and the days (`weekdays`), so that a
/// build without that block still has something on them.
bool givesWay(ExploreSection section, DateTime day) {
  final Object? to = section.json['givesWay'];
  if (to is! Map) return false;
  final Object? days = to['weekdays'];
  return days is List &&
      days.contains(day.weekday) &&
      kExploreBlocks.containsKey(to['to']);
}

/// The day's own row of drawn cards, large and whole ([PosterCard]): what
/// the app has that is most beautiful, on the two days that had none of
/// their own (Saturday the ones played with a finger, Sunday the true
/// stories). It draws the drawing the reader meets inside, so it needs no
/// picture of its own; a card retired, or with no poster, is passed over.
///
/// A block to itself and not one more `kind`, so that a build that does not
/// know it leaves the whole section out.
class DailyDrawnBlock extends ExploreBlock with SectionLayout {
  const DailyDrawnBlock();

  @override
  String get name => 'daily-drawn';

  @override
  bool get onSubjectPages => false;

  @override
  Widget? build(
    BuildContext context,
    ExploreHost host,
    ExploreSection section,
  ) {
    final ExploreShelves shelves = ExploreShelves.of(host);
    final List<Pill> cards = [
      for (final DailyItem i in dailyRowOf(
        section,
        host.app.today,
        host.language,
        count: kDailyRow.value,
        isRead: (p) => !shelves.unread(p),
      ))
        i.pill!,
    ];
    if (cards.isEmpty) return null;
    shelves.onDay.addAll([for (final Pill p in cards) p.id]);
    final double tall = kDailyDrawn.value.toDouble();
    final double wide = PosterCard.widthFor(tall);
    return _DayFrame(
      host: host,
      section: section,
      child: SideRow(
        height: tall + 4,
        gap: 12,
        count: cards.length,
        itemBuilder: (context, i) {
          final Pill pill = cards[i];
          host.seen(section, pill);
          return GestureDetector(
            key: ValueKey('daily-drawn-${pill.id}'),
            behavior: HitTestBehavior.opaque,
            onTap: () {
              HapticFeedback.lightImpact();
              host.open(section, cards, pill);
            },
            child: PosterCard(
              pill: pill,
              width: wide,
              radius: 24,
              read: host.isRead(pill),
            ),
          );
        },
      ),
    );
  }
}

/// The day's thing under its name: the weekday at the right, level with it,
/// and what tomorrow's is underneath, so a reader sees at a glance that this
/// one is today's and that every day brings its own (the owner, 29 December
/// 2026, looked at the page and thought the day's things gone).
class _DayFrame extends StatelessWidget {
  const _DayFrame({
    required this.host,
    required this.section,
    required this.child,
  });

  final ExploreHost host;
  final ExploreSection section;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final RemoteContext who = host.app.remoteContext(host.language);
    // A thing for certain days, not one that stands there all week.
    final bool ofADay = weekdaysOf(section.audience).isNotEmpty;
    final String? next = ofADay && kDailyTomorrow.on(who)
        ? tomorrowsTitle(host, section, who)
        : null;
    return SectionFrame(
      title: section.title(host.language),
      line: section.subtitle(host.language),
      trailing: ofADay && kDailyWeekday.on(who)
          ? Text(
              _weekday(context, who.now),
              key: const ValueKey('daily-weekday'),
              style: AppText.label(
                size: 12,
                spacing: 1.1,
                color: context.p.inkFaint,
              ),
            )
          : null,
      child: next == null
          ? child
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                child,
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: _tomorrow(context, next),
                ),
              ],
            ),
    );
  }

  static String _weekday(BuildContext context, DateTime day) {
    final Locale locale = Localizations.localeOf(context);
    final String name = DateFormat.EEEE(locale.toLanguageTag()).format(day);
    return locale.languageCode == 'tr'
        ? name.replaceAll('i', 'İ').toUpperCase()
        : name.toUpperCase();
  }

  /// "Tomorrow: Take a guess", the name a step brighter than the word.
  Widget _tomorrow(BuildContext context, String what) {
    final String line = context.l10n.dailyTomorrow(what);
    final int at = line.indexOf(what);
    final Color ink = context.p.ink;
    return Text.rich(
      key: const ValueKey('daily-tomorrow'),
      TextSpan(
        children: [
          TextSpan(text: line.substring(0, at)),
          TextSpan(
            text: what,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: ink.withValues(alpha: 0.82),
            ),
          ),
          TextSpan(text: line.substring(at + what.length)),
        ],
      ),
      style: AppText.body(
        size: 13,
        height: 1.3,
        color: ink.withValues(alpha: 0.5),
      ),
    );
  }
}

/// The name of the thing tomorrow brings where [today]'s section stands:
/// the first of the document's own, of this block, that is for tomorrow's
/// weekday and for the reader [who] will be then. Null when tomorrow has
/// none, or the same section again.
String? tomorrowsTitle(
  ExploreHost host,
  ExploreSection today,
  RemoteContext who,
) {
  final DateTime now = who.now;
  final RemoteContext then = RemoteContext(
    platform: who.platform,
    build: who.build,
    language: who.language,
    plus: who.plus,
    trial: who.trial,
    daysSinceInstall: who.daysSinceInstall + 1,
    now: DateTime(now.year, now.month, now.day + 1, now.hour, now.minute),
  );
  for (final ExploreSection s in exploreSections(Remote.config)) {
    if (s.block != const DailyCardBlock().name &&
        s.block != const DailyDrawnBlock().name) {
      continue;
    }
    if (weekdaysOf(s.audience).isEmpty || isReplaced(s)) continue;
    if (givesWay(s, then.now)) continue;
    if (!Audience.allows(s.audience, then, salt: s.id)) continue;
    return s.id == today.id ? null : s.title(host.language);
  }
  return null;
}

/// The card itself, whichever of the five it is.
class DailyCard extends StatelessWidget {
  const DailyCard({
    super.key,
    required this.host,
    required this.section,
    required this.item,
    this.beside = const [],
  });

  final ExploreHost host;
  final ExploreSection section;
  final DailyItem item;

  /// The rest of its row, a swipe away once it is open.
  final List<DailyItem> beside;

  String get _kind => section.get<String>('kind')!;

  /// The words of the section's own buttons, in the reader's language.
  String _word(String field, String fallback) =>
      section.text(field, host.language) ?? fallback;

  void _open(BuildContext context) {
    HapticFeedback.lightImpact();
    final Pill? pill = item.pill;
    host.note(section, 'daily card opened', {
      'kind': _kind,
      if (pill != null) 'pill_id': pill.id,
      if (pill == null) 'name': item.text('name'),
    });
    switch (_kind) {
      case 'person' || 'number':
        // Its answer is on the card already: read, and never asked later.
        if (pill != null && host is BetHost) {
          (host as BetHost).revealed(section, pill);
        }
        host.openScreen(
          section,
          DailyCardPage.route(
            item: item,
            kind: _kind,
            tag: _tag,
            takeTitle: _word('take', 'What to take from it'),
            sourceWord: _word('sourceWord', 'Source'),
            photoWord: _word('photoWord', 'Photo'),
          ),
        );
      case 'story' when pill!.scene is StoryScene:
        final RenderObject? box = context.findRenderObject();
        host.playStory(
          section,
          _shelf(pill),
          pill,
          box is RenderBox && box.hasSize
              ? box.localToGlobal(Offset.zero) & box.size
              : null,
        );
      default:
        host.open(section, _shelf(pill!), pill);
    }
  }

  List<Pill> _shelf(Pill pill) =>
      beside.isEmpty ? [pill] : [for (final DailyItem i in beside) ?i.pill];

  String get _tag => 'daily-${section.id}';

  @override
  Widget build(BuildContext context) {
    if (item.pill case final Pill pill) host.seen(section, pill);
    final String button = _word('button', 'Read');
    final Color accent = item.colour('accent', Colors.white);
    final double title = kDailyTitle.value.toDouble();
    return Semantics(
      container: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _open(context),
        child: switch (_kind) {
          'person' => _person(context, accent, title, button),
          'story' => DailyFrame(
            ground: item.colour('colour', const Color(0xFF120C07)),
            art: DailyPhoto(image: item.text('image') ?? ''),
            scrim: item.colour('colour', const Color(0xFF120C07)),
            children: [
              DailyTitle(item.text('question')!, size: title),
              const SizedBox(height: 22),
              DailyButton(button, onTap: () => _open(context)),
            ],
          ),
          'number' => DailyFrame(
            ground: item.colour('colour', const Color(0xFF2047F5)),
            art: Padding(
              padding: const EdgeInsets.fromLTRB(14, 18, 14, 6),
              child: NumberArt(item: item, tag: _tag),
            ),
            artShare: .5,
            children: [
              _Figure(item.text('figure')!),
              const SizedBox(height: 10),
              NumberLines(item: item),
              const SizedBox(height: 20),
              DailyButton(button, onTap: () => _open(context)),
            ],
          ),
          _ => DailyFrame(
            ground: Color.lerp(
              item.colour('colour', const Color(0xFF6E3AFF)),
              Colors.black,
              .86,
            )!,
            glow: item.colour('colour', const Color(0xFF6E3AFF)),
            art: GemArt(glow: item.colour('colour', const Color(0xFF6E3AFF))),
            artShare: .56,
            middle: true,
            children: [
              DailyTitle(
                item.text('question')!,
                size: title,
                align: TextAlign.center,
              ),
              if (item.text('note') case final String note) ...[
                const SizedBox(height: 10),
                Text(
                  note,
                  textAlign: TextAlign.center,
                  style: AppText.body(
                    size: 16,
                    height: 1.35,
                    color: Colors.white.withValues(alpha: .78),
                  ),
                ),
              ],
              const SizedBox(height: 22),
              DailyButton(button, onTap: () => _open(context)),
            ],
          ),
        },
      ),
    );
  }

  Widget _person(
    BuildContext context,
    Color accent,
    double title,
    String button,
  ) {
    final Color ground = Color.lerp(accent, Colors.black, .93)!;
    final List<Widget> words = [
      Text(
        item.text('name')!,
        style: AppText.body(
          size: 15,
          weight: FontWeight.w700,
          color: Color.lerp(accent, Colors.white, .3),
        ),
      ),
      const SizedBox(height: 8),
      DailyTitle(item.text('line')!, size: title),
      const SizedBox(height: 22),
      DailyButton(button, onTap: () => _open(context)),
    ];
    return PersonFace(
      tag: _tag,
      image: item.text('image')!,
      tall: kDailyHeight.value * .84,
      corners: 30,
      sink: ground,
      fade: DailyFrame.sinking(ground, from: .3),
      type: title,
      under: 22 + 54,
      words: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: words,
      ),
      child: DailyFrame(
        ground: ground,
        art: DailyPhoto(image: item.text('image')!, tag: _tag),
        scrim: ground,
        children: words,
      ),
    );
  }
}

/// A figure across the card, as large as it goes on one line.
class _Figure extends StatelessWidget {
  const _Figure(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      maxLines: 1,
      style: AppText.display(
        size: 78,
        weight: FontWeight.w600,
        height: 1,
        spacing: -3.2,
        color: Colors.white,
      ),
    ),
  );
}

/// What a figure counts, and under it, in the lit dots' colour, the part of
/// it they are. On paper a light colour is no colour for letters: those
/// words are ink, with the colour under them as a marker leaves it.
class NumberLines extends StatelessWidget {
  const NumberLines({
    super.key,
    required this.item,
    this.align = TextAlign.start,
    this.ink = Colors.white,
    this.marked = false,
  });

  final DailyItem item;
  final TextAlign align;
  final Color ink;

  /// Whether the lit words are marked rather than coloured.
  final bool marked;

  /// How far the marker runs past the words, each side.
  static const double marker = 9;

  static TextStyle get style => AppText.body(
    size: 18,
    weight: FontWeight.w500,
    height: 1.32,
    color: Colors.white,
  );

  static const TextStyle _strong = TextStyle(
    fontWeight: FontWeight.w700,
    fontVariations: [FontVariation('wght', 700)],
  );

  @override
  Widget build(BuildContext context) {
    final Color accent = item.colour('accent', const Color(0xFFFFE600));
    final String? lit = item.text('lit');
    final TextStyle base = style.copyWith(color: ink);
    if (marked && lit != null) {
      return Column(
        crossAxisAlignment: switch (align) {
          TextAlign.center => CrossAxisAlignment.center,
          _ => CrossAxisAlignment.start,
        },
        children: [
          Text(item.text('line') ?? '', textAlign: align, style: base),
          const SizedBox(height: 5),
          DecoratedBox(
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(marker, 2, marker, 3),
              child: Text(
                lit,
                textAlign: align,
                style: base.merge(_strong).copyWith(color: inkOn(accent)),
              ),
            ),
          ),
        ],
      );
    }
    return Text.rich(
      textAlign: align,
      TextSpan(
        text: item.text('line'),
        children: [
          if (lit != null)
            TextSpan(
              text: '\n$lit',
              style: _strong.copyWith(color: accent),
            ),
        ],
      ),
      style: base,
    );
  }
}
