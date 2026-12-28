part of 'paywall_screen.dart';

// The paywall's first screen, showing what it sells (the owner, 26 December
// 2026): over the headline a hand of three of the app's own things — a card
// to read, whole, at the middle, a course and a book at its sides — then the
// words of the door the reader came through, one line saying what the free
// plan has and what Astute+ has, two more things it gives, and the plans
// with no grey boxes under them. `paywall.show` off, the opening is the one
// before: the month, the plan, the day it ends.

/// Whether the paywall opens on what it sells (`paywall.show`).
const RemoteFlag kPaywallShowFlag = RemoteFlag('paywall.show', fallback: true);

/// How tall the hand over the headline may be, in points
/// (`paywall.showTall`). It takes the room the words and the plans leave it,
/// so that the first screen always stands whole ([_FirstFold]), and never
/// more than keeps its things on the screen.
const RemoteNumber kPaywallShowTall = RemoteNumber(
  'paywall.showTall',
  fallback: 208,
  min: 110,
  max: 280,
);

/// How many things the hand holds (`paywall.showThings`): the card alone at
/// 1, a course and a book at its sides at 3, one more of each past them,
/// running off the screen, at 5.
const RemoteNumber kPaywallShowThings = RemoteNumber(
  'paywall.showThings',
  fallback: 3,
  min: 1,
  max: 5,
);

/// How many things Astute+ gives are named under the headline
/// (`paywall.showPoints`).
const RemoteNumber kPaywallShowPoints = RemoteNumber(
  'paywall.showPoints',
  fallback: 2,
  min: 0,
  max: 4,
);

/// The cards that may stand at the middle of the hand, one a subject, each a
/// question whole on a small card: today's is one of the reader's subjects,
/// or one of the first four. `paywall.json`'s `cards` stand in their place.
const List<String> kPaywallShowCards = [
  'nature-longest-straw',
  'psychology-seven-percent',
  'economics-home-or-office',
  'technology-induction-magnetic-field',
  'space-gravity-delay',
  'human_body-dream-switch',
  'thinking-eyes-dont-tell',
  'history-daily-rome-2',
  'maths-knot-tricolorability',
  'music-piano-1',
  'food-shark-fin-soup',
  'science-cooking-reactions-3',
  'science-3',
  'philosophy-3',
  'pop_culture-3',
  'technology-4',
  'language-4',
  'sport-scoring-4',
  'weird_facts-air-holds-you-up',
  'life-book-deep-work-4',
];

/// The books that may stand at its side, the ones most people have heard of.
/// `paywall.json`'s `books` stand in their place.
const List<String> kPaywallShowBooks = [
  'thinking-fast-and-slow',
  'atomic-habits',
  'sapiens',
  'the-psychology-of-money',
  'influence',
  'quiet',
];

/// The things named under the headline, in the order they are offered:
/// `paywall.json`'s `points` stand in their place.
const List<String> _kShowOrder = ['ask', 'books', 'five', 'coach', 'read'];

/// What each door's headline and its line say already, so that nothing is
/// named twice on one screen.
const Map<PaywallVariant, _Glyph> _kSaid = {
  PaywallVariant.outcome: _Glyph.five,
  PaywallVariant.five: _Glyph.five,
  PaywallVariant.record: _Glyph.gap,
  PaywallVariant.read: _Glyph.read,
  PaywallVariant.ask: _Glyph.ask,
  PaywallVariant.listen: _Glyph.listen,
  PaywallVariant.books: _Glyph.books,
};

/// The things named on the first screen: the server's, in its order, or the
/// first of the build's that the headline has not said and that are switched
/// on for this reader.
List<_Feature> _pointsOf(
  AppLocalizations l,
  PaywallVariant variant, {
  required bool ai,
  required bool listen,
}) {
  final Map<String, _Feature> all = {
    for (final _Feature f in _features(l, variant, ai: ai, listen: listen))
      f.glyph.name: f,
  };
  // A course's door has just said the courses: of the shelf that holds them
  // and the books, the books' own words, on one line.
  if (all[_Glyph.books.name] case final _Feature shelf
      when variant == PaywallVariant.paths) {
    all[shelf.glyph.name] = (
      glyph: shelf.glyph,
      title: l.paywallBooksTitle
          .replaceFirst(RegExp(r'(?<=[、，])\n'), '')
          .replaceFirst('\n', ' ')
          .replaceFirst(RegExp(r'[.。]$'), ''),
      sub: shelf.sub,
    );
  }
  final List<String> asked = PaywallRemote.points();
  return [
    for (final String name in asked.isEmpty ? _kShowOrder : asked)
      if (asked.isNotEmpty || name != _kSaid[variant]?.name) ?all[name],
  ].take(kPaywallShowPoints.value.toInt()).toList();
}

/// Which day it is, for what changes from one to the next.
int _showDay() {
  final DateTime now = DateTime.now();
  return DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(2026)).inDays;
}

/// The card at the middle of the hand: a real one of the app's, picked for
/// its question, of a subject the reader leans to where there is one. The
/// same all day, and another the next.
Pill? _showCard(BuildContext context, AppState app) {
  final DateTime now = DateTime.now();
  final Set<String> named = {
    ...PaywallRemote.cards().isEmpty
        ? kPaywallShowCards
        : PaywallRemote.cards(),
  };
  final Map<String, Pill> live = {
    for (final Pill p in PillBank.cards)
      if (named.contains(p.id) && dealableOn(p, now)) p.id: p,
  };
  final List<Pill> all = [for (final String id in named) ?live[id]];
  final Set<String?> leaning = {
    for (final String k in leaningSubjects(app)) kTopics[k]?.name,
  };
  final List<Pill> own = [
    for (final Pill p in all)
      if (leaning.contains(p.topic)) p,
  ];
  final List<Pill> from = own.isNotEmpty ? own : all.take(4).toList();
  if (from.isNotEmpty) return from[_showDay() % from.length];
  // None of them in this bank: any card of the reader's whose question
  // stands whole.
  return _previewCards(
    context,
    subjects: [...leaningSubjects(app), ..._stripOrder],
    tile: const Size(128, 160),
    count: 1,
  ).firstOrNull;
}

/// The courses for the hand, today's first, none of [card]'s own subject
/// where there is another: two things of one colour read as one.
List<Course> _showCourses(Pill? card) {
  final List<String> named = PaywallRemote.courses();
  final List<Course> all = [
    for (final Course c in kCourses)
      if (named.isEmpty || named.contains(c.id)) c,
  ];
  final List<Course> others = [
    for (final Course c in all)
      if (c.subject.name != card?.topic) c,
  ];
  return _fromToday(others.isEmpty ? all : others);
}

/// The books for the hand, today's first.
List<CardBook> _showBooks() {
  final List<String> named = PaywallRemote.books().isEmpty
      ? kPaywallShowBooks
      : PaywallRemote.books();
  final List<CardBook> all = booksOf(PillBank.live, today: DateTime.now());
  final List<CardBook> known = [
    for (final String id in named) ?all.where((b) => b.id == id).firstOrNull,
  ];
  return _fromToday(known.isEmpty ? all : known);
}

List<T> _fromToday<T>(List<T> all) {
  if (all.isEmpty) return all;
  final int at = _showDay() % all.length;
  return [...all.skip(at), ...all.take(at)];
}

/// A hand of what Astute+ opens, held up over the headline: a real card at
/// the middle, its question whole, a course at its left and a book by its own
/// cover at its right. It is dealt once, from the middle out, and stands.
/// Looked at, not read aloud.
class _ShowHand extends StatelessWidget {
  const _ShowHand({super.key, required this.card});

  final Pill? card;

  /// The card as it is laid out, and how tall what stands beside it is, to
  /// the hand's height.
  static const Size _cardSize = Size(144, 176);
  static const double _beside = 0.83;

  /// The card where the hand is small: fewer points round its question, so
  /// that made small with it the question is still read.
  static const Size _smallCard = Size(121, 148);
  static const double _small = 132;

  /// How wide a course is to its height.
  static double get _courseWide => kCourseWide.value / 100;

  /// How far from the middle the thing beside the card stands, and the one
  /// past it, to the hand's height: the first just under the card's edge, the
  /// next half behind it.
  static double _at(int i) {
    final double side = _beside * _courseWide;
    final double first =
        (_cardSize.width / _cardSize.height + side) / 2 - 0.015;
    return i.sign * (i.abs() < 2 ? first : first + side * 0.72);
  }

  /// The tallest hand whose three things stand whole on a screen [wide]
  /// across: past three they run off it, as they are meant to.
  static double tallestOn(double wide) =>
      (wide - 12) / 2 / (_at(1) + _beside * (_courseWide / 2 + 0.061));

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: IgnorePointer(
      child: LayoutBuilder(
        builder: (context, box) => OverflowBox(
          // To the screen's edges, past the page's own margins; never under
          // the page's own width, which is wider than a small phone's screen
          // where the page is laid out large and made smaller to fit.
          maxWidth: math.max(box.minWidth, MediaQuery.sizeOf(context).width),
          child: _hand(context, box.maxHeight),
        ),
      ),
    ),
  );

  Widget _hand(BuildContext context, double tall) {
    // Every one laid out at the size it has in the app, then made small.
    Widget at(double height, Size size, Widget child) => SizedBox(
      height: height,
      width: height * size.width / size.height,
      child: FittedBox(
        child: SizedBox.fromSize(size: size, child: child),
      ),
    );
    final double beside = tall * _beside;
    final double shelf = kCourseTall.value.toDouble();
    final Size course = Size(shelf * _courseWide, shelf);
    Widget ofCourse(Course c) => at(
      beside,
      course,
      CourseBox(
        title: c.title,
        color: c.color,
        seed: c.id,
        shape: 1,
        object: CourseObject(course: c),
        onTap: () {},
      ),
    );
    Widget ofBook(CardBook b) =>
        at(beside, const Size(120, 180), BookCover(book: b, width: 120));
    final int things = kPaywallShowThings.value.toInt();
    final List<Course> courses = _showCourses(card);
    final List<CardBook> books = _showBooks();
    // From the ends in, so that the card lies on top of all of them: the
    // place of each, counted from the middle.
    final List<(int, Widget)> hand = [
      if (things > 3 && books.length > 1) (-2, ofBook(books[1])),
      if (things > 4 && courses.length > 1) (2, ofCourse(courses[1])),
      if (things > 1 && courses.isNotEmpty) (-1, ofCourse(courses[0])),
      if (things > 2 && books.isNotEmpty) (1, ofBook(books[0])),
      if (card case final Pill p)
        (
          0,
          tall < _small
              ? at(tall, _smallCard, _ShowCard(p, dense: true))
              : at(tall, _cardSize, _ShowCard(p)),
        ),
    ];
    final bool still = MediaQuery.disableAnimationsOf(context);
    return MediaQuery.withNoTextScaling(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 780),
        curve: Curves.easeOutCubic,
        builder: (context, t, _) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            for (final (int i, Widget child) in hand)
              Transform.translate(
                offset: Offset(
                  _at(i) * tall * t,
                  tall * 0.016 * i * i * t + (1 - t) * 26,
                ),
                child: Transform.rotate(
                  angle: i.sign * (i.abs() < 2 ? 0.122 : 0.2) * t,
                  child: Opacity(
                    opacity: (t * 1.6).clamp(0.0, 1.0),
                    child: child,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The card at the middle: its subject's colour and mark, and its question,
/// whole, as a card of the day has them.
class _ShowCard extends StatelessWidget {
  const _ShowCard(this.pill, {this.dense = false});

  final Pill pill;

  /// Closer set, for a small hand.
  final bool dense;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: cardFace(context, pill.color, radius: dense ? 18 : 20).copyWith(
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: context.p.isDark ? 0.42 : 0.2),
          blurRadius: 24,
          offset: const Offset(0, 8),
        ),
      ],
    ),
    child: Padding(
      padding: dense
          ? const EdgeInsets.fromLTRB(12, 13, 6, 12)
          : const EdgeInsets.fromLTRB(15, 17, 12, 15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SubjectIcon(
            subject: pill.topic,
            size: dense ? 19 : 23,
            ink: pill.ink,
            stroke: 2.1,
          ),
          SizedBox(height: dense ? 4 : 8),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.bottomStart,
              child: FitText(
                pill.question,
                maxLines: 5,
                minSize: 13,
                wholeWords: true,
                style: AppText.display(
                  size: dense ? 17 : 19.5,
                  weight: FontWeight.w600,
                  height: 1.12,
                  spacing: -0.3,
                  color: pill.ink,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// The things Astute+ gives, one short line each: a tick in one of the
/// headline's colours, and the name.
class _ShowPoints extends StatelessWidget {
  const _ShowPoints({super.key, required this.points, required this.short});

  final List<_Feature> points;
  final bool short;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final List<Color> hues = p.isDark ? _perkHues : _perkHuesOnPaper;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (int i, _Feature f) in points.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : (short ? 4 : 8)),
            child: Row(
              children: [
                Icon(
                  Icons.check_rounded,
                  size: short ? 18 : 20,
                  color: hues[i % hues.length],
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FitText(
                    f.title,
                    maxLines: 1,
                    minSize: 12.5,
                    style: AppText.body(
                      size: short ? 14.5 : 16,
                      weight: FontWeight.w600,
                      height: 1.25,
                      color: p.ink,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// The line under the headline: on one line where it fits at nearly its own
/// size, else on two, broken where a sentence ends — what the free plan has
/// on the one, what Astute+ has on the other — and evenly where none ends
/// between them.
class _DoorLine extends StatelessWidget {
  const _DoorLine(this.text, {super.key, required this.style});

  final String text;
  final TextStyle style;

  /// Where a sentence ends and another begins.
  static final RegExp _stop = RegExp(r'(?<=[.?!])\s+|(?<=[。？！])');

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final TextStyle whole = DefaultTextStyle.of(context).style.merge(style);
      double wide(String words, double size) {
        final TextPainter painter = TextPainter(
          text: TextSpan(
            text: words,
            style: whole.copyWith(fontSize: size),
          ),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
          locale: Localizations.maybeLocaleOf(context),
          maxLines: 1,
        )..layout();
        final double width = painter.width;
        painter.dispose();
        return width;
      }

      final double size = style.fontSize!;
      final double least = size - 1.5;
      if (wide(text, least) <= box.maxWidth) {
        return FitText(text, maxLines: 1, minSize: least, style: style);
      }
      String? broken;
      double shortest = box.maxWidth;
      for (final Match m in _stop.allMatches(text)) {
        if (m.end >= text.length) continue;
        final String first = text.substring(0, m.start);
        final String second = text.substring(m.end);
        final double widest = math.max(wide(first, least), wide(second, least));
        if (widest <= shortest) {
          shortest = widest;
          broken = '$first\n$second';
        }
      }
      return FitText(
        broken ?? text,
        maxLines: 2,
        minSize: broken == null ? 12.5 : least,
        balanced: broken == null,
        style: style,
      );
    },
  );
}

/// The parts of the first screen, from the top.
enum _Fold { hand, words, plans, more }

/// The first screen, whole on the screen it is on: the hand, the words, the
/// plans, and the arrow that says there is more under them.
///
/// The words and the plans are as tall as they are — a language longer than
/// another, a line of two — and the hand takes what is left, so that no plan
/// is ever half under the button (the owner, 14 December 2026: a screen that
/// scrolls a little is not good). Where even a small hand has no room it
/// steps aside for the plans, and where the words alone are taller than the
/// screen, at a reader's largest text, the page scrolls. What is left over
/// once the hand is as tall as it may be goes to the air between them.
class _FirstFold extends SlottedMultiChildRenderObjectWidget<_Fold, RenderBox> {
  const _FirstFold({
    super.key,
    required this.height,
    required this.most,
    required this.short,
    required this.hand,
    required this.words,
    required this.plans,
    required this.more,
  });

  /// What the screen has for it.
  final double height;

  /// How tall the hand may be.
  final double most;

  /// On a short phone, where the air gives way first.
  final bool short;

  final Widget hand;
  final Widget words;
  final Widget plans;
  final Widget more;

  @override
  Iterable<_Fold> get slots => _Fold.values;

  @override
  Widget childForSlot(_Fold slot) => switch (slot) {
    _Fold.hand => hand,
    _Fold.words => words,
    _Fold.plans => plans,
    _Fold.more => more,
  };

  @override
  _RenderFirstFold createRenderObject(BuildContext context) =>
      _RenderFirstFold(height, most, short);

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderFirstFold renderObject,
  ) => renderObject
    ..height = height
    ..most = most
    ..short = short;
}

class _RenderFirstFold extends RenderBox
    with SlottedContainerRenderObjectMixin<_Fold, RenderBox> {
  _RenderFirstFold(this._height, this._most, this._short);

  double _height;
  set height(double value) {
    if (value == _height) return;
    _height = value;
    markNeedsLayout();
  }

  double _most;
  set most(double value) {
    if (value == _most) return;
    _most = value;
    markNeedsLayout();
  }

  bool _short;
  set short(bool value) {
    if (value == _short) return;
    _short = value;
    markNeedsLayout();
  }

  /// The smallest hand worth showing: under it the card's question is too
  /// small to read.
  static const double least = 88;

  /// The least air over the words, and over the plans: the chip on the
  /// year's plan stands out of it.
  double get _overWords => _short ? 13 : 20;
  double get _overPlans => _short ? 19 : 24;

  /// Whether all of it stands on the screen.
  bool get whole => _whole;
  bool _whole = false;
  bool _shown = false;

  @override
  void setupParentData(RenderObject child) {
    if (child.parentData is! BoxParentData) child.parentData = BoxParentData();
  }

  @override
  void performLayout() {
    final double width = constraints.maxWidth;
    RenderBox of(_Fold slot) => childForSlot(slot)!;
    void put(_Fold slot, double y) =>
        (of(slot).parentData! as BoxParentData).offset = Offset(0, y);
    final BoxConstraints across = BoxConstraints.tightFor(width: width);
    double tall = 0;
    for (final _Fold slot in const [_Fold.words, _Fold.plans, _Fold.more]) {
      of(slot).layout(across, parentUsesSize: true);
      tall += of(slot).size.height;
    }
    final double room = _height - tall - _overWords - _overPlans;
    _shown = room >= least;
    final double hand = _shown ? math.min(room, _most) : 0;
    of(_Fold.hand).layout(BoxConstraints.tight(Size(width, hand)));
    // With the hand away the words start under the way out, close.
    final double overWords = _shown ? _overWords : 6;
    final double spare = _height - hand - overWords - _overPlans - tall;
    _whole = spare >= 0;
    final double air = math.max(0, spare);
    double y = hand + overWords + air * 0.3;
    put(_Fold.hand, air * 0.06);
    put(_Fold.words, y);
    y += of(_Fold.words).size.height + _overPlans + air * 0.26;
    put(_Fold.plans, y);
    y += of(_Fold.plans).size.height;
    final double foot = math.max(y + of(_Fold.more).size.height, _height);
    put(_Fold.more, foot - of(_Fold.more).size.height);
    size = constraints.constrain(Size(width, foot));
  }

  Iterable<RenderBox> get _seen => [
    for (final _Fold slot in _Fold.values)
      if (slot != _Fold.hand || _shown) ?childForSlot(slot),
  ];

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final RenderBox child in _seen) {
      context.paintChild(
        child,
        offset + (child.parentData! as BoxParentData).offset,
      );
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    for (final RenderBox child in _seen.toList().reversed) {
      final bool hit = result.addWithPaintOffset(
        offset: (child.parentData! as BoxParentData).offset,
        position: position,
        hitTest: (result, at) => child.hitTest(result, position: at),
      );
      if (hit) return true;
    }
    return false;
  }

  @override
  void visitChildrenForSemantics(RenderObjectVisitor visitor) =>
      _seen.forEach(visitor);
}

/// The line round a plan where the paywall shows what it sells: the
/// headline's colours round the plan picked, a hairline round the other,
/// and nothing behind either.
class _PlanLine extends CustomPainter {
  const _PlanLine({
    required this.colours,
    required this.quiet,
    required this.on,
  });

  final List<Color> colours;
  final Color quiet;
  final bool on;

  @override
  void paint(Canvas canvas, Size size) {
    final double w = on ? 2 : 1;
    final Rect r = (Offset.zero & size).deflate(w / 2);
    final Paint line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w;
    if (on) {
      line.shader = LinearGradient(colors: colours).createShader(r);
    } else {
      line.color = quiet;
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(r, const Radius.circular(20)),
      line,
    );
  }

  @override
  bool shouldRepaint(_PlanLine old) =>
      old.on != on || old.quiet != quiet || old.colours != colours;
}
