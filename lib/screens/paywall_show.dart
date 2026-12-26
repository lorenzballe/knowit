part of 'paywall_screen.dart';

// The paywall's first screen, showing what it sells (the owner, 26 December
// 2026): over the headline a hand of the app's own things — cards of the
// reader's subjects, a course, books by their covers — then the words of
// the door the reader came through, three things Astute+ gives, and the
// plans with no grey boxes under them. `paywall.show` off, the opening is
// the one before: the month, the plan, the day it ends.

/// Whether the paywall opens on what it sells (`paywall.show`).
const RemoteFlag kPaywallShowFlag = RemoteFlag('paywall.show', fallback: true);

/// How tall the hand over the headline is, in points (`paywall.showTall`):
/// a little less on a short phone.
const RemoteNumber kPaywallShowTall = RemoteNumber(
  'paywall.showTall',
  fallback: 164,
  min: 110,
  max: 260,
);

/// How many things Astute+ gives are named on the first screen
/// (`paywall.showPoints`).
const RemoteNumber kPaywallShowPoints = RemoteNumber(
  'paywall.showPoints',
  fallback: 3,
  min: 0,
  max: 4,
);

/// The things named on the first screen: the door's own first, then the
/// day's five, the shelves and the coach, or the days read where the
/// answers by Claude are off.
List<_Feature> _pointsOf(
  AppLocalizations l,
  PaywallVariant variant, {
  required bool ai,
}) {
  final List<_Feature> all = _features(l, variant, ai: ai);
  _Feature? of(_Glyph g) => all.where((f) => f.glyph == g).firstOrNull;
  final List<_Glyph> order = [
    if (variant != PaywallVariant.outcome) all.first.glyph,
    _Glyph.five,
    _Glyph.books,
    _Glyph.coach,
    _Glyph.read,
  ];
  return [
    for (final _Glyph g in {...order}) ?of(g),
  ].take(kPaywallShowPoints.value.toInt()).toList();
}

/// A hand of what Astute+ opens, held up over the headline: a course in the
/// middle, a card of the reader's subjects at each side of it, and a book
/// by its own cover at each end, running off the screen. It is dealt once,
/// from the middle out, and stands. Looked at, not read aloud.
class _ShowHand extends StatelessWidget {
  const _ShowHand({super.key, required this.tall, required this.cards});

  final double tall;
  final List<Pill> cards;

  /// The course in the middle: one of a subject the reader leaned to, or
  /// the first, a new one each day.
  static Course? _course(List<Pill> cards) {
    if (kCourses.isEmpty) return null;
    final Set<String> near = {for (final Pill p in cards) p.topic};
    final List<Course> own = [
      for (final Course c in kCourses)
        if (near.contains(kTopics[c.subject]?.name)) c,
    ];
    final List<Course> from = own.isEmpty ? kCourses : own;
    return from[DateTime.now().day % from.length];
  }

  static List<CardBook> _books() {
    final DateTime now = DateTime.now();
    final List<CardBook> all = booksOf(PillBank.live, today: now);
    if (all.length < 2) return all;
    final int at = now.day % all.length;
    return [all[at], all[(at + all.length ~/ 2) % all.length]];
  }

  @override
  Widget build(BuildContext context) {
    final List<CardBook> books = _books();
    final Course? course = _course(cards);
    // Every one laid out at the size it has in the app, then made small.
    Widget at(double height, Size size, Widget child) => SizedBox(
      height: height,
      width: height * size.width / size.height,
      child: FittedBox(
        child: SizedBox.fromSize(size: size, child: child),
      ),
    );
    Widget card(Pill p) => at(tall * 0.84, const Size(128, 160), _ShowCard(p));
    Widget book(CardBook b) =>
        at(tall * 0.8, const Size(120, 180), BookCover(book: b, width: 120));
    final Widget? middle = course == null
        ? (cards.length > 2 ? card(cards[2]) : null)
        : at(
            tall * 0.94,
            const Size(176, 238),
            CourseBox(
              title: course.title,
              color: course.color,
              seed: course.id,
              shape: 1,
              object: CourseObject(course: course),
              onTap: () {},
            ),
          );
    // From the ends in, so the middle lies on top. How far from the middle,
    // in the hand's heights; how far down; how much it is turned.
    final List<(double, Widget)> hand = [
      if (books.isNotEmpty) (-2, book(books[0])),
      if (books.length > 1) (2, book(books[1])),
      if (cards.isNotEmpty) (-1, card(cards[0])),
      if (cards.length > 1) (1, card(cards[1])),
      if (middle != null) (0, middle),
    ];
    final bool still = MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox(
          height: tall,
          child: MediaQuery.withNoTextScaling(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: still ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 780),
              curve: Curves.easeOutCubic,
              builder: (context, t, _) => LayoutBuilder(
                builder: (context, box) {
                  // The ends run off the screen a little on every phone.
                  final double step = math.min(
                    tall * 0.56,
                    box.maxWidth * 0.235,
                  );
                  return Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      for (final (double i, Widget child) in hand)
                        Transform.translate(
                          offset: Offset(
                            i * step * t,
                            tall * 0.035 * i * i * t + (1 - t) * 26,
                          ),
                          child: Transform.rotate(
                            angle: i * 0.085 * t,
                            child: Opacity(
                              opacity: (t * 1.6).clamp(0.0, 1.0),
                              child: child,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A card of the hand: its subject's colour and its mark, large. Its words
/// would be cut by the cards over it, and say nothing cut.
class _ShowCard extends StatelessWidget {
  const _ShowCard(this.pill);

  final Pill pill;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: pill.color,
      borderRadius: BorderRadius.circular(18),
    ),
    // Left of the middle or right of it as the hand opens, so the course
    // lying on its inner edge never covers it.
    child: Center(
      child: SubjectIcon(
        subject: pill.topic,
        size: 58,
        ink: pill.ink,
        stroke: 1.6,
      ),
    ),
  );
}

/// The door a course opened, in the words of what it gives, the part after
/// its comma painted: the older headline counted ten cards, which is not
/// what is wanted from a course.
({String title, String mark}) _wholeCourses(AppLocalizations l) {
  final String title = l.perkPathsTitle;
  final int at = title.lastIndexOf(RegExp('[,，、]'));
  return (title: title, mark: at < 0 ? '' : title.substring(at + 1).trim());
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
            padding: EdgeInsets.only(top: i == 0 ? 0 : (short ? 5 : 8)),
            child: Row(
              children: [
                Icon(
                  Icons.check_rounded,
                  size: 20,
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
