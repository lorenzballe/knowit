/// A question with a few answers, played where it stands
/// (daily_card_block.dart, kind `poll`): one is tapped and locked in, and
/// the card fills with what everybody picked, moving as others answer.
///
/// What comes after is the document's to say. With no `correct` it is a
/// poll and nobody is right. With one, the answer is told at once; or, when
/// a day is set for it (`reveal`: a date on the item, or a weekday on a
/// section of the week), not before that day: until then the card says when,
/// and on the day it comes back first, with the answer and who got it
/// wrong. A `correct` still missing on its day is on its way, never made up.
library;

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart' show SvgPicture;
import 'package:intl/intl.dart' show DateFormat, NumberFormat;

import '../../../data/pills_repository.dart' show dateKey;
import '../../../remote/knobs.dart';
import '../../../remote/remote.dart' show RemoteContext;
import '../../../sync/daily_says.dart';
import '../../../theme.dart';
import '../../../utils/share_text.dart';
import '../../../widgets/balanced_text.dart';
import '../../explore_block.dart';
import '../bets/day_others.dart' show LiveDot, OptionShare;
import '../bets/parts.dart' show BetInk;
import 'daily_card_block.dart';
import 'daily_card_line.dart';
import 'daily_card_play.dart';
import 'daily_card_rows.dart' show DailyHeadline;

/// How tall the card stands with three answers, in points; one more or one
/// less moves it by a row.
const RemoteNumber kDailyPoll = RemoteNumber(
  'daily.poll',
  fallback: 440,
  min: 390,
  max: 540,
);

/// How tall a question's own drawing stands over it, in points; 0 leaves
/// it out. Smaller where the phone is short, so that the card fits whole.
const RemoteNumber kDailyPollArt = RemoteNumber(
  'daily.pollArt',
  fallback: 124,
  min: 0,
  max: 200,
);

/// Whether a question answered on an earlier day is folded to a line, which
/// opens it again.
const RemoteFlag kDailyPollFold = RemoteFlag('daily.pollFold', fallback: true);

/// Whether a question can be sent to a friend while its answer is to come.
const RemoteFlag kDailyAsk = RemoteFlag('daily.ask', fallback: true);

/// How many questions come at each turn.
const RemoteNumber kDailyPolls = RemoteNumber(
  'daily.polls',
  fallback: 1,
  min: 1,
  max: 4,
);

/// For how many days after it is out an answer waits for a reader who has
/// not been back since.
const RemoteNumber kDailyOwed = RemoteNumber(
  'daily.owedDays',
  fallback: 14,
  min: 0,
  max: 60,
);

/// What the card says of itself; `{n}` is where a number goes, `{day}` the
/// day the answer comes.
typedef PollWords = ({
  String lock,
  String next,
  String first,
  String many,
  String same,
  String got,
  String missed,
  String wrong,
  String wrongToo,
  String later,
  String soon,
  String back,
  String ask,
});

/// How far a question has come.
enum PollStage {
  /// Not answered.
  asks,

  /// Answered; its answer comes on a day still ahead.
  waits,

  /// Answered, its day come, and the document does not say the answer yet.
  soon,

  /// Answered, and nobody is right.
  open,

  /// Answered, and told who was right.
  told,
}

/// One question in the row, and the day its answer is out: null for one
/// told at once, or never.
@immutable
class PollAsk {
  const PollAsk(this.item, {this.reveal});

  final DailyItem item;
  final DateTime? reveal;

  static DateTime _day(DateTime d) => DateTime.utc(d.year, d.month, d.day);

  /// How many days ago the answer came out; negative while it is ahead.
  int since(DateTime today) => _day(today).difference(_day(reveal!)).inDays;

  PollStage stage(DateTime today) {
    if (DailyPlayed.of(item.id) == null) return PollStage.asks;
    if (DailyPlayed.toldOn(item.id) != null && item.correct != null) {
      return PollStage.told;
    }
    if (reveal == null) {
      return item.correct == null ? PollStage.open : PollStage.told;
    }
    if (since(today) < 0) return PollStage.waits;
    return item.correct == null ? PollStage.soon : PollStage.told;
  }

  /// Whether the reader answered before it was out, and is told today.
  bool back(DateTime today) {
    if (reveal == null || stage(today) != PollStage.told) return false;
    final String? told = DailyPlayed.toldOn(item.id);
    return told == null || told == dateKey(today);
  }
}

/// Whether [ask] was answered before [today], and has nothing new to tell.
bool pollFolded(PollAsk ask, DateTime today) {
  final String? said = DailyPlayed.saidOn(ask.item.id);
  return said != null && said != dateKey(today) && !ask.back(today);
}

/// The questions a row of [section] shows on [today]: first those the
/// reader answered whose answer has come out since, then this turn's.
List<PollAsk> pollRowOf(
  ExploreSection section,
  DateTime today,
  String language, {
  int? count,
}) {
  final List<DailyItem> all = [
    if (section.get<List<Object?>>('items') case final List<Object?> raw)
      for (final Object? one in raw)
        if (one is Map<String, Object?>)
          if (DailyItem(one, language) case final DailyItem item
              when item.fits('poll'))
            item,
  ];
  if (all.isEmpty) return const [];
  final bool weekly = section.json['per'] == 'week';
  final Object? weekday = section.json['reveal'];
  final int most = math.min(count ?? kDailyPolls.value, all.length);

  // This turn's, [back] weeks ago.
  List<PollAsk> turn(int back) {
    final DateTime on = DateTime(today.year, today.month, today.day - 7 * back);
    final int from = dailyTurn(
      on,
      start: dailyStart(section),
      count: all.length,
      weekdays: weekdaysOf(section.audience),
      weekly: weekly,
      step: most,
    );
    return [
      for (int i = 0; i < most; i++)
        if (all[(from + i) % all.length] case final DailyItem item)
          PollAsk(
            item,
            reveal:
                item.reveal ??
                (weekly && weekday is int && weekday >= 1 && weekday <= 7
                    ? DateTime(on.year, on.month, on.day - on.weekday + weekday)
                    : null),
          ),
    ];
  }

  final List<PollAsk> now = turn(0);
  final Set<String> there = {for (final PollAsk a in now) a.item.id};
  final List<PollAsk> before = [
    if (weekly && weekday is int)
      for (int w = 1; w <= (kDailyOwed.value / 7).ceil(); w++) ...turn(w),
    for (final DailyItem i in all)
      if (i.reveal != null) PollAsk(i, reveal: i.reveal),
  ];
  return [
    for (final PollAsk a in before)
      if (a.back(today) && a.since(today) <= kDailyOwed.value)
        if (there.add(a.item.id)) a,
    ...now,
  ];
}

double _more(BuildContext context) =>
    1 + (MediaQuery.textScalerOf(context).scale(16) / 16 - 1).clamp(0, 1) * .7;

/// The row, once it is known what was answered before. Dealt once a day, so
/// that no question leaves from under the reader's finger as it is told.
class PollRow extends StatefulWidget {
  const PollRow({
    super.key,
    required this.host,
    required this.section,
    required this.words,
  });

  final ExploreHost host;
  final ExploreSection section;
  final PollWords words;

  @override
  State<PollRow> createState() => _PollRowState();
}

class _PollRowState extends State<PollRow> {
  List<PollAsk> _asks = const [];
  Object? _dealt;

  /// Whether the reader has opened a question folded away.
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    DailySays.resend();
    if (!DailyPlayed.known) {
      DailyPlayed.load().then((_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = widget.host.app.today;
    if (DailyPlayed.known) {
      final Object now = (
        dateKey(today),
        widget.host.language,
        widget.section.json,
        kDailyPolls.value,
      );
      if (_dealt != now) {
        _dealt = now;
        _opened = false;
        _asks = pollRowOf(widget.section, today, widget.host.language);
      }
    }
    final int rows = [for (final PollAsk a in _asks) a.item.options.length]
        .fold(_asks.isEmpty ? 3 : 2, math.max);
    final double words =
        (kDailyPoll.value + (rows - 3) * (_Answer.tall + _Answer.gap)) *
        _more(context);
    final bool drawn = _asks.isEmpty || _asks.any((a) => a.item.art != null);
    final double art = drawn ? _artRoom(context, words) : 0;
    final double tall =
        words +
        (art == 0 ? 0 : art + PollCard.under) +
        (_asks.any((a) => a.back(today)) ? PollCard.over * _more(context) : 0) +
        4;
    if (_asks.isEmpty) return SizedBox(height: tall);
    Widget card(int i, VoidCallback? next) => PollCard(
      key: ValueKey('poll-${_asks[i].item.id}'),
      host: widget.host,
      section: widget.section,
      ask: _asks[i],
      art: art,
      words: widget.words,
      onNext: next,
    );
    if (_asks.length == 1) {
      final bool folded =
          !_opened &&
          pollFolded(_asks.single, today) &&
          kDailyPollFold.on(widget.host.app.remoteHere);
      final Widget one = folded
          ? PollCard(
              key: const ValueKey('poll-folded'),
              host: widget.host,
              section: widget.section,
              ask: _asks.single,
              words: widget.words,
              onNext: null,
              onOpen: () {
                HapticFeedback.selectionClick();
                setState(() => _opened = true);
              },
            )
          : SizedBox(height: tall - 4, child: card(0, null));
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            // At once where less motion is asked for: a change of size with
            // no time to happen in is an error in Flutter.
            child: MediaQuery.disableAnimationsOf(context)
                ? one
                : AnimatedSize(
                    duration: const Duration(milliseconds: 420),
                    curve: Curves.easeInOutCubicEmphasized,
                    alignment: Alignment.topCenter,
                    child: one,
                  ),
          ),
        ),
      );
    }
    return DealtRow(
      height: tall,
      count: _asks.length,
      resume: kDailyResume.on(widget.host.app.remoteHere),
      done: (i) => DailyPlayed.of(_asks[i].item.id) != null,
      itemBuilder: (context, i, next) => card(i, next),
    );
  }
}

/// The room for a drawing over [words] points of card: what the knob says,
/// or what the phone has left between its bars; none when that is little.
double _artRoom(BuildContext context, double words) {
  final MediaQueryData at = MediaQuery.of(context);
  final double left =
      at.size.height -
      at.viewPadding.vertical -
      _aroundCard -
      words -
      PollCard.under;
  final double art = math.min(kDailyPollArt.value.toDouble(), left);
  return art < 56 ? 0 : art;
}

/// The app's tabs, and a section's title over its card.
const double _aroundCard = 116;

class PollCard extends StatefulWidget {
  const PollCard({
    super.key,
    required this.host,
    required this.section,
    required this.ask,
    required this.words,
    required this.onNext,
    this.art = 0,
    this.onOpen,
  });

  /// What stands between the drawing and the question.
  static const double under = 16;

  /// The line over an answer that came out since, and its gap.
  static const double over = 28;

  final ExploreHost host;
  final ExploreSection section;
  final PollAsk ask;
  final PollWords words;
  final VoidCallback? onNext;

  /// How tall the question's drawing stands; 0 for none.
  final double art;

  /// What opens it again, on a question folded away; null on a whole one.
  final VoidCallback? onOpen;

  @override
  State<PollCard> createState() => _PollCardState();
}

class _PollCardState extends State<PollCard>
    with TickerProviderStateMixin, ToldByOthers {
  /// The answer tapped, before it is locked in.
  int? _at;

  /// Whether the answer that came out since is told on the card: a beat
  /// after it is met, so that it is seen to come.
  late bool _tells = !_back || DailyPlayed.toldOn(_item.id) != null;
  Timer? _telling;

  DailyItem get _item => widget.ask.item;
  DateTime get _today => widget.host.app.today;
  bool get _back => widget.ask.back(_today);

  PollStage get _stage {
    final PollStage now = widget.ask.stage(_today);
    return now == PollStage.told && !_tells ? PollStage.waits : now;
  }

  @override
  String get sayKind => 'poll';
  @override
  String? get sayId => _item.sayId;
  @override
  int? get me => DailyPlayed.of(_item.id)?.toInt();
  @override
  VoidCallback? get onNext => widget.onNext;
  @override
  RemoteContext get here => widget.host.app.remoteHere;

  @override
  void initState() {
    super.initState();
    if (!_tells) {
      _telling = Timer(const Duration(milliseconds: 900), () {
        if (!mounted) return;
        HapticFeedback.mediumImpact();
        setState(() => _tells = true);
        DailyPlayed.tell(_item.id, dateKey(_today));
      });
    }
  }

  @override
  void dispose() {
    _telling?.cancel();
    super.dispose();
  }

  void _pick(int i) {
    if (me != null) return;
    HapticFeedback.selectionClick();
    setState(() => _at = i);
    if (!kDailyConfirm.on(here)) _lock();
  }

  void _lock() {
    final int? at = _at;
    if (at == null || me != null) return;
    HapticFeedback.mediumImpact();
    DailyPlayed.keep(_item.id, at);
    DailyPlayed.sayOn(_item.id, dateKey(_today));
    if (sayId case final String id) DailySays.say(sayKind, id, at);
    final PollStage now = widget.ask.stage(_today);
    if (now == PollStage.told) {
      DailyPlayed.tell(_item.id, dateKey(_today));
    } else if (now == PollStage.waits && _item.correct != null) {
      // The morning it is out, the day's notification says so.
      DailyPlayed.owe(dateKey(widget.ask.reveal!), _item.text('question')!);
      unawaited(widget.host.app.refreshDailyReminder());
    }
    setState(told);
    widget.host.note(widget.section, 'daily played', {
      'kind': 'poll',
      'item': _item.id,
      'answer': at,
      if (_item.correct case final int correct) 'correct': correct,
    });
  }

  String _day() {
    final DateTime out = widget.ask.reveal!;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    return (widget.ask.since(_today) > -7
            ? DateFormat.EEEE(locale)
            : DateFormat.MMMMd(locale))
        .format(out);
  }

  String get _later => widget.words.later.replaceFirst('{day}', _day());

  @override
  Widget build(BuildContext context) {
    final Color ground = _item.colour('colour', const Color(0xFF6E3AFF));
    // Black on the subjects the app writes on in black, white on the rest.
    final bool light = ground.computeLuminance() > .27;
    final Color ink = light ? const Color(0xFF0A0A0C) : Colors.white;
    final BetInk inks = BetInk(
      ground: ground,
      ink: ink,
      fill: ink.withValues(alpha: .14),
      hair: ink.withValues(alpha: .24),
      sub: ink.withValues(alpha: .7),
      onInk: ground,
      mark: ink,
    );
    final double more = _more(context);
    final PollStage stage = _stage;
    final bool said = stage != PollStage.asks;
    if (widget.onOpen != null) return _folded(stage, ground, ink, more);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: ground,
        borderRadius: BorderRadius.circular(28),
      ),
      padding: const EdgeInsets.all(kDailyPad),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_back)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                widget.words.back,
                key: const ValueKey('poll-back'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(
                  size: 15,
                  weight: FontWeight.w700,
                  color: ink.withValues(alpha: .82),
                ),
              ),
            ),
          if (widget.art > 0)
            if (_item.art case final String art) ...[
              ExcludeSemantics(
                child: SizedBox(
                  height: widget.art,
                  child: SvgPicture.string(
                    art,
                    key: const ValueKey('poll-art'),
                    placeholderBuilder: (_) => const SizedBox.shrink(),
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ),
              const SizedBox(height: PollCard.under),
            ],
          Expanded(
            child: DailyHeadline(
              text: _item.text('question')!,
              min: 16,
              max: 25,
              height: 1.12,
              low: false,
              color: ink,
            ),
          ),
          const SizedBox(height: 12),
          for (final (int i, String label) in _item.options.indexed) ...[
            if (i > 0) const SizedBox(height: _Answer.gap),
            _Answer(
              key: ValueKey('poll-answer-$i'),
              label: label,
              height: _Answer.tall * more,
              ink: inks,
              look: _look(i, stage),
              share: said && enough
                  ? others!.share((place) => place == i)
                  : null,
              // Nobody is said to be right: the reader's own stands out.
              strong: stage == PollStage.told ? i == _item.correct : i == me,
              mine: i == me,
              onTap: said ? null : () => _pick(i),
            ),
          ],
          const SizedBox(height: 14),
          SizedBox(
            height: _foot * more,
            child: Stack(
              children: [
                // Before it is answered: when the answer comes, so that
                // nobody waits for it after the button.
                if (widget.ask.reveal != null && widget.ask.since(_today) < 0)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 2,
                    child: IgnorePointer(
                      child: AnimatedOpacity(
                        opacity: said ? 0 : 1,
                        duration: const Duration(milliseconds: 160),
                        child: _one(
                          _later,
                          size: 15,
                          weight: FontWeight.w600,
                          color: ink.withValues(alpha: .86),
                        ),
                      ),
                    ),
                  ),
                Positioned.fill(
                  child: DailyLock(
                    name: 'poll',
                    label: widget.words.lock,
                    nextLabel: widget.words.next,
                    ready: _at != null,
                    locked: said,
                    at: openedTold ? 1 : null,
                    ink: light ? ink : const Color(0xFFF2F1EC),
                    ground: light
                        ? const Color(0xFFF2F1EC)
                        : const Color(0xFF0A0A0C),
                    onLock: _lock,
                    onNext: widget.onNext,
                    beside: AnimatedSwitcher(
                      duration: Duration(
                        milliseconds: MediaQuery.disableAnimationsOf(context)
                            ? 0
                            : 360,
                      ),
                      layoutBuilder: (now, before) => Stack(
                        fit: StackFit.expand,
                        children: [...before, ?now],
                      ),
                      child: KeyedSubtree(
                        key: ValueKey(stage),
                        child: _says(stage, ink),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The room under the answers: the button with a line over it, and then
  /// everything the card has to say, in the same place.
  static const double _foot = 104;

  _Look _look(int i, PollStage stage) => switch (stage) {
    PollStage.asks => i == _at ? _Look.chosen : _Look.idle,
    PollStage.told when i == _item.correct => _Look.right,
    PollStage.told when i == me => _Look.wrong,
    PollStage.told => _Look.idle,
    _ => i == me ? _Look.chosen : _Look.idle,
  };

  Widget _one(
    String words, {
    required double size,
    required FontWeight weight,
    required Color color,
    Key? key,
  }) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Text(
      words,
      key: key,
      maxLines: 1,
      style: AppText.body(
        size: size,
        weight: weight,
        height: 1.25,
        color: color,
      ),
    ),
  );

  /// A question folded away: how it stands, beside its drawing.
  Widget _folded(PollStage stage, Color ground, Color ink, double more) {
    final int? answer = stage == PollStage.told ? _item.correct : me;
    final String? answered = answer == null ? null : _item.options[answer];
    final String? head = _head(stage);
    final Widget? under = stage == PollStage.waits || stage == PollStage.soon
        ? _many(ink)
        : answered == null
        ? null
        : Text(
            answered,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.body(
              size: 15,
              weight: FontWeight.w500,
              color: ink.withValues(alpha: .86),
            ),
          );
    return Semantics(
      button: true,
      label: _item.text('question'),
      child: GestureDetector(
        key: const ValueKey('poll-open'),
        behavior: HitTestBehavior.opaque,
        onTap: widget.onOpen,
        child: Container(
          constraints: const BoxConstraints(minHeight: 104),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          decoration: BoxDecoration(
            color: ground,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (head != null)
                      BalancedText(
                        head,
                        style: AppText.body(
                          size: 17,
                          weight: FontWeight.w700,
                          height: 1.2,
                          color: ink,
                        ),
                      ),
                    if (under != null) ...[const SizedBox(height: 5), under],
                  ],
                ),
              ),
              // With large text its words need the whole width.
              if (_item.art case final String art when more < 1.1) ...[
                const SizedBox(width: 14),
                ExcludeSemantics(
                  child: SvgPicture.string(
                    art,
                    width: 112,
                    height: 52,
                    placeholderBuilder: (_) => const SizedBox.shrink(),
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// The line in bold: when the answer comes, or how it went.
  String? _head(PollStage stage) {
    final SayCounts? others = this.others;
    final int? me = this.me;
    String part(double share) => percentOf(context, share);
    return switch (stage) {
      PollStage.asks => null,
      PollStage.waits => _later,
      PollStage.soon => widget.words.soon,
      PollStage.open =>
        others == null
            ? null
            : !enough
            ? widget.words.first
            : widget.words.same.replaceFirst(
                '{n}',
                part(others.share((p) => p == me)),
              ),
      PollStage.told => _verdict(others, part),
    };
  }

  /// How many have answered so far, moving as they do; null while that is
  /// not known.
  Widget? _many(Color ink) {
    final SayCounts? others = this.others;
    if (others == null) return null;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (enough) ...[
            LiveDot(color: ink, beat: others.n),
            const SizedBox(width: 8),
          ],
          Text(
            enough
                ? widget.words.many.replaceFirst(
                    '{n}',
                    NumberFormat.decimalPattern(
                      Localizations.localeOf(context).toLanguageTag(),
                    ).format(others.n + 1),
                  )
                : widget.words.first,
            key: const ValueKey('poll-many'),
            maxLines: 1,
            style: AppText.body(
              size: 15,
              weight: FontWeight.w500,
              color: ink.withValues(alpha: .86),
            ),
          ),
        ],
      ),
    );
  }

  /// What is said under the answers once the reader has: a line in bold,
  /// and what stands under it.
  Widget _says(PollStage stage, Color ink) {
    final String? head = _head(stage);
    final String? line = stage == PollStage.open || stage == PollStage.told
        ? _item.text('line')
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (head != null)
          _one(
            head,
            key: const ValueKey('poll-says'),
            size: 17,
            weight: FontWeight.w700,
            color: ink,
          ),
        if (line != null) ...[
          const SizedBox(height: 4),
          Expanded(
            child: DailyHeadline(
              key: const ValueKey('poll-why'),
              text: line,
              min: 12.5,
              max: 16,
              height: 1.32,
              low: false,
              plain: true,
              color: ink.withValues(alpha: .94),
            ),
          ),
        ] else if (stage != PollStage.told) ...[
          const SizedBox(height: 6),
          // On a poll the line in bold has said it already while they are few.
          if (stage != PollStage.open || enough) ?_many(ink),
          const Spacer(),
          if (kDailyAsk.on(here)) _askButton(ink),
        ],
      ],
    );
  }

  Widget _askButton(Color ink) => Semantics(
    button: true,
    label: widget.words.ask,
    excludeSemantics: true,
    child: GestureDetector(
      key: const ValueKey('poll-ask'),
      behavior: HitTestBehavior.opaque,
      onTap: _ask,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: ink.withValues(alpha: .16),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.ios_share_rounded, size: 18, color: ink),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  widget.words.ask,
                  maxLines: 1,
                  style: AppText.body(
                    size: 15.5,
                    weight: FontWeight.w700,
                    color: ink,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  /// The question and its answers, to whoever the reader picks: never which
  /// one they locked in, nor what the others say.
  Future<void> _ask() async {
    HapticFeedback.selectionClick();
    widget.host.note(widget.section, 'daily asked', {
      'kind': 'poll',
      'item': _item.id,
    });
    final String text = [
      _item.text('question')!,
      [for (final String o in _item.options) '– $o'].join('\n'),
      'https://astutetheapp.com/get',
    ].join('\n\n');
    if (!await shareText(text)) {
      await Clipboard.setData(ClipboardData(text: text));
    }
  }

  /// "You got it · 56% got it wrong".
  String _verdict(SayCounts? others, String Function(double) part) {
    final bool right = me == _item.correct;
    final String mine = right ? widget.words.got : widget.words.missed;
    if (others == null || !enough) return mine;
    final double wrong = others.share((p) => p != _item.correct);
    final String rest = (right ? widget.words.wrong : widget.words.wrongToo)
        .replaceFirst('{n}', part(wrong));
    return '$mine · $rest';
  }
}

enum _Look { idle, chosen, right, wrong }

/// One of the answers: tapped it is full; once everybody's are known it
/// fills to the part of them that picked it.
class _Answer extends StatelessWidget {
  const _Answer({
    super.key,
    required this.label,
    required this.height,
    required this.ink,
    required this.look,
    required this.share,
    required this.strong,
    required this.mine,
    required this.onTap,
  });

  static const double tall = 52;
  static const double gap = 8;

  final String label;
  final double height;
  final BetInk ink;
  final _Look look;

  /// The part of the others that picked it, 0 to 1; null while not known.
  final double? share;

  /// Whether its fill is solid: the right one, or the reader's own where
  /// nobody is right.
  final bool strong;
  final bool mine;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final double? share = this.share;
    final bool still = MediaQuery.disableAnimationsOf(context);
    final Duration motion = Duration(milliseconds: still ? 0 : 200);
    final bool full =
        share == null && (look == _Look.chosen || look == _Look.right);
    final String? percent = share == null ? null : percentOf(context, share);
    final IconData? icon = switch (look) {
      _Look.right => Icons.check_rounded,
      _Look.wrong => Icons.close_rounded,
      _ => null,
    };
    Widget row(Color fg) => Padding(
      padding: const EdgeInsets.fromLTRB(16, 3, 16, 3),
      child: Row(
        children: [
          Expanded(child: _Words(label, color: fg)),
          if (icon != null) ...[
            const SizedBox(width: 8),
            Icon(icon, size: 20, color: fg),
          ],
          // Once it is known whose is right, and nobody else's is, there is
          // no figure to keep room for.
          if (percent != null || icon == null)
            SizedBox(
              width: 48,
              child: percent == null
                  ? null
                  : FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerEnd,
                      child: Text(
                        percent,
                        maxLines: 1,
                        style:
                            AppText.body(
                              size: 15,
                              weight: FontWeight.w700,
                              color: fg,
                            ).copyWith(
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
                    ),
            ),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      selected: look == _Look.chosen,
      label: [label, ?percent].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: motion,
          curve: Curves.easeOutCubic,
          height: height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: full
                ? ink.ink
                : share == null && look == _Look.wrong
                ? ink.ink.withValues(alpha: .28)
                : ink.fill,
            borderRadius: BorderRadius.circular(16),
          ),
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: still ? 0 : 420),
            layoutBuilder: (now, before) =>
                Stack(fit: StackFit.expand, children: [...before, ?now]),
            child: share == null
                ? KeyedSubtree(
                    key: const ValueKey('words'),
                    child: row(full ? ink.onInk : ink.ink),
                  )
                : OptionShare(
                    key: ValueKey((strong, look)),
                    share: share,
                    right: strong,
                    mine: mine,
                    ink: ink,
                    words: (context, color) => row(color),
                  ),
          ),
        ),
      ),
    );
  }
}

/// An answer's words, as large as two lines let them be.
class _Words extends StatelessWidget {
  const _Words(this.text, {required this.color});

  final String text;
  final Color color;

  static TextStyle _style(double size, Color color) => AppText.body(
    size: size,
    weight: FontWeight.w600,
    height: 1.15,
    color: color,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final TextPainter p = TextPainter(
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        locale: Localizations.maybeLocaleOf(context),
      );
      final TextStyle base = DefaultTextStyle.of(context).style;
      double size = 16.5;
      for (; size > 12.5; size -= .5) {
        p
          ..text = TextSpan(text: text, style: base.merge(_style(size, color)))
          ..layout(maxWidth: box.maxWidth);
        if (p.height <= box.maxHeight && p.minIntrinsicWidth <= box.maxWidth) {
          break;
        }
      }
      p.dispose();
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: BalancedText(text, style: _style(size, color)),
      );
    },
  );
}
