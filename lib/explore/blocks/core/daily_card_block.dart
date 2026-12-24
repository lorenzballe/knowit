/// The one large card of the day on Explore: a person, a number, a question
/// to take a side on, a hard question or a true story, each a picture and a
/// few words, one a day.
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

import '../../../data/pill_bank.dart';
import '../../../models/pill.dart';
import '../../../remote/knobs.dart';
import '../../../theme.dart';
import '../../../widgets/explore/section_look.dart' show colourOf;
import '../../explore_block.dart';
import '../bets/bet_host.dart';
import 'daily_card_art.dart';
import 'daily_card_page.dart';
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

/// What the block draws.
const Set<String> kDailyKinds = {'person', 'number', 'side', 'hard', 'story'};

/// Which of [count] things is shown on [today]: the week's, counted from
/// the Monday of [start], or, a turn at a time, one for each day of
/// [weekdays] that came round since. Never negative, so a phone whose clock
/// is before [start] still shows one.
int dailyTurn(
  DateTime today, {
  required DateTime start,
  required int count,
  List<int> weekdays = const [],
  bool weekly = false,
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
  if (weekly) return week % count;
  if (weekdays.isEmpty) return days % count;
  final List<int> on = [...weekdays.toSet()]..sort();
  final int before = on.where((d) => d < day.weekday).length;
  return (week * on.length + before) % count;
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

  String? text(String field) => wordsOf(json[field], language);
  Color colour(String field, Color fallback) =>
      colourOf(json[field]) ?? fallback;

  List<String> get story => [
    if (json['story'] case final List<Object?> all)
      for (final Object? p in all) ?wordsOf(p, language),
  ];

  /// Whether it says all that [kind] draws.
  bool fits(String kind) => switch (kind) {
    'person' =>
      text('name') != null &&
          text('line') != null &&
          text('image') != null &&
          story.isNotEmpty,
    'number' => pill != null && text('figure') != null && text('line') != null,
    'side' => pill != null && text('question') != null && sides.length == 2,
    'hard' || 'story' => pill != null && text('question') != null,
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
    start:
        DateTime.tryParse(section.get<String>('start') ?? '') ??
        DateTime(2026, 12, 28),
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
    final DailyItem? item = dailyItemOf(section, host.app.today, host.language);
    if (item == null) return null;
    return SectionFrame(
      title: section.title(host.language),
      line: section.subtitle(host.language),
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

/// The card itself, whichever of the five it is.
class DailyCard extends StatelessWidget {
  const DailyCard({
    super.key,
    required this.host,
    required this.section,
    required this.item,
  });

  final ExploreHost host;
  final ExploreSection section;
  final DailyItem item;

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
          [pill],
          pill,
          box is RenderBox && box.hasSize
              ? box.localToGlobal(Offset.zero) & box.size
              : null,
        );
      default:
        host.open(section, [pill!], pill);
    }
  }

  String get _tag => 'daily-${section.id}';

  @override
  Widget build(BuildContext context) {
    if (item.pill case final Pill pill) host.seen(section, pill);
    if (_kind == 'side') {
      return SideCard(
        host: host,
        section: section,
        item: item,
        words: (
          hear: _word('hear', 'Then hear the other side'),
          keep: _word('keep', 'I’m staying'),
          move: _word('move', 'I’ve switched'),
          kept: _word('kept', 'You heard them out, and stayed.'),
          moved: _word('moved', 'You changed your mind.'),
        ),
      );
    }
    final String button = _word('button', 'Read');
    final Color accent = item.colour('accent', Colors.white);
    final double title = kDailyTitle.value.toDouble();
    return Semantics(
      container: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _open(context),
        child: switch (_kind) {
          'person' => DailyFrame(
            ground: Color.lerp(accent, Colors.black, .93)!,
            art: DailyPhoto(image: item.text('image')!, tag: _tag),
            scrim: Color.lerp(accent, Colors.black, .93)!,
            children: [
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
            ],
          ),
          'story' => DailyFrame(
            ground: item.colour('colour', const Color(0xFF120C07)),
            art: DailyPhoto(image: item.text('image') ?? '', tag: _tag),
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
/// it they are.
class NumberLines extends StatelessWidget {
  const NumberLines({super.key, required this.item});

  final DailyItem item;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = AppText.body(
      size: 18,
      weight: FontWeight.w500,
      height: 1.32,
      color: Colors.white,
    );
    return Text.rich(
      TextSpan(
        text: item.text('line'),
        children: [
          if (item.text('lit') case final String lit)
            TextSpan(
              text: '\n$lit',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation('wght', 700)],
                color: item.colour('accent', const Color(0xFFFFE600)),
              ),
            ),
        ],
      ),
      style: style,
    );
  }
}

/// A question with no right answer: two colours, one for each side. The
/// reader takes one, and the other comes across the card with the best that
/// can be said for it; then they say whether it moved them.
class SideCard extends StatefulWidget {
  const SideCard({
    super.key,
    required this.host,
    required this.section,
    required this.item,
    required this.words,
  });

  final ExploreHost host;
  final ExploreSection section;
  final DailyItem item;
  final ({String hear, String keep, String move, String kept, String moved})
  words;

  @override
  State<SideCard> createState() => _SideCardState();
}

class _SideCardState extends State<SideCard>
    with SingleTickerProviderStateMixin {
  /// The side taken, and once the other was heard, whether it moved them.
  int? _side;
  bool? _moved;

  late final AnimationController _push = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 720),
  );

  @override
  void initState() {
    super.initState();
    _recall();
  }

  @override
  void didUpdateWidget(SideCard old) {
    super.didUpdateWidget(old);
    if (old.item.pill?.id != widget.item.pill?.id) _recall();
  }

  /// A side taken before is still taken: the card opens on what the other
  /// side says.
  void _recall() {
    final int? given = int.tryParse(
      widget.host.app.answerFor(widget.item.pill!.id)?.response ?? '',
    );
    _side = given == 0 || given == 1 ? given : null;
    _moved = null;
    _push.value = _side == null ? 0 : 1;
  }

  @override
  void dispose() {
    _push.dispose();
    super.dispose();
  }

  void _take(int side) {
    HapticFeedback.mediumImpact();
    setState(() => _side = side);
    widget.host.lean(widget.item.pill!, side, 50);
    if (MediaQuery.disableAnimationsOf(context)) {
      _push.value = 1;
    } else {
      _push.forward(from: 0);
    }
  }

  void _say(bool moved) {
    HapticFeedback.lightImpact();
    widget.host.note(widget.section, 'side heard', {
      'pill_id': widget.item.pill!.id,
      'side': _side,
      'moved': moved,
    });
    setState(() => _moved = moved);
  }

  @override
  Widget build(BuildContext context) {
    final List<Color> colours = [
      widget.item.colour('left', const Color(0xFFFF00A8)),
      widget.item.colour('right', const Color(0xFF6E3AFF)),
    ];
    final int? side = _side;
    return AnimatedBuilder(
      animation: _push,
      builder: (context, _) {
        final double t = Curves.easeInOutCubicEmphasized.transform(_push.value);
        // Where the two colours meet, of the card's width: the middle, then
        // a strip of the reader's own side left at its edge.
        final double seam = side == null
            ? .5
            : side == 0
            ? .5 - .41 * t
            : .5 + .41 * t;
        final bool heard = side != null && _push.value > .45;
        return ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: CustomPaint(
            painter: SeamPainter(colours[0], colours[1], seam),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: kDailyHeight.value.toDouble(),
              ),
              child: Opacity(
                opacity: side == null
                    ? 1
                    : (heard ? (_push.value - .45) / .55 : 1 - _push.value / .3)
                          .clamp(0, 1),
                child: heard ? _other(1 - side) : _ask(),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _ask() {
    final DailyItem item = widget.item;
    final sides = item.sides;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 26, 14, 24),
      child: Column(
        // A short question leaves room: shared out, never left at the foot.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: DailyTitle(
              item.text('question')!,
              size: kDailyTitle.value.toDouble(),
              align: TextAlign.center,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: SideArt(item: item),
          ),
          Column(
            children: [
              Row(
                children: [
                  for (final int i in const [0, 1]) ...[
                    if (i == 1) const SizedBox(width: 12),
                    Expanded(
                      child: DailyButton(
                        sides[i].label,
                        key: ValueKey('side-$i'),
                        onTap: () => _take(i),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              Text(
                widget.words.hear,
                textAlign: TextAlign.center,
                style: AppText.body(
                  size: 14,
                  weight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _other(int other) {
    final said = widget.item.sides[other];
    final bool? moved = _moved;
    return LayoutBuilder(
      builder: (context, box) {
        final double strip = box.maxWidth * .09;
        return Padding(
          padding: EdgeInsets.fromLTRB(
            24 + (other == 1 ? strip : 0),
            28,
            24 + (other == 0 ? strip : 0),
            24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: SideArt(item: widget.item, small: true)),
              const SizedBox(height: 24),
              DailyTitle(said.title, size: kDailyTitle.value - 1),
              const SizedBox(height: 12),
              Text(
                said.text,
                style: AppText.body(
                  size: 16,
                  weight: FontWeight.w500,
                  height: 1.42,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 24),
              if (moved != null)
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 54),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      moved ? widget.words.moved : widget.words.kept,
                      style: AppText.body(
                        size: 17,
                        weight: FontWeight.w700,
                        height: 1.3,
                        color: Colors.white,
                      ),
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: DailyButton(
                        widget.words.keep,
                        key: const ValueKey('side-keep'),
                        quiet: true,
                        onTap: () => _say(false),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DailyButton(
                        widget.words.move,
                        key: const ValueKey('side-move'),
                        onTap: () => _say(true),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}
