part of 'three.dart';

// The top slot when the remote document plays it as something other than
// the day's game (daily_slot.dart): a cover in the first card's colour that
// says what it is and opens it in one tap — a card or a few in the deck
// viewer, a story played full screen, a film, or another part of the app.
// And the layout every state of the slot shares: as tall as what it holds,
// or, where the day asks for room, at least that tall with the words
// balanced in it and the controls at the foot.

/// Three parts one under another: [children] are the head, the middle and
/// the foot. As tall as they are together, or [least] where that is more:
/// then the head stays at the top, the foot at the bottom, and the middle
/// stands in the middle of the room between them ([balance]) or under the
/// head.
class SlotSpread extends MultiChildRenderObjectWidget {
  const SlotSpread({
    super.key,
    required this.least,
    required this.balance,
    required super.children,
  }) : assert(children.length == 3);

  final double least;
  final bool balance;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderSlotSpread(least, balance);

  @override
  void updateRenderObject(BuildContext context, RenderSlotSpread renderObject) {
    renderObject
      ..least = least
      ..balance = balance;
  }
}

class _SpreadData extends ContainerBoxParentData<RenderBox> {}

class RenderSlotSpread extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SpreadData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SpreadData> {
  RenderSlotSpread(this._least, this._balance);

  double _least;
  set least(double v) {
    if (v == _least) return;
    _least = v;
    markNeedsLayout();
  }

  bool _balance;
  set balance(bool v) {
    if (v == _balance) return;
    _balance = v;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SpreadData) child.parentData = _SpreadData();
  }

  @override
  void performLayout() {
    final double width = constraints.maxWidth;
    final BoxConstraints inner = BoxConstraints.tightFor(width: width);
    final List<RenderBox> kids = [];
    RenderBox? child = firstChild;
    while (child != null) {
      child.layout(inner, parentUsesSize: true);
      kids.add(child);
      child = childAfter(child);
    }
    final double top = kids[0].size.height;
    final double mid = kids[1].size.height;
    final double foot = kids[2].size.height;
    final double together = top + mid + foot;
    final double height = constraints.constrainHeight(
      math.max(together, _least),
    );
    final double free = math.max(0, height - together);
    (kids[0].parentData! as _SpreadData).offset = Offset.zero;
    // The middle a little over the centre of its room: the eye's middle.
    (kids[1].parentData! as _SpreadData).offset = Offset(
      0,
      top + (_balance ? free * 0.44 : 0),
    );
    (kids[2].parentData! as _SpreadData).offset = Offset(0, height - foot);
    size = Size(width, height);
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}

/// Where [context] is on the screen, for a story to grow out of.
Rect? _rectOf(BuildContext context) {
  final RenderObject? box = context.findRenderObject();
  if (box is! RenderBox || !box.hasSize) return null;
  return box.localToGlobal(Offset.zero) & box.size;
}

/// Opens [pill], one of the slot's [cards], as the day's slot says a tap
/// on it opens (SlotScope.opensFor), or as [opens] says: the card in the
/// deck viewer, played as a story, its film, or the slot's link. What
/// cannot be done — a film for a card that is none, a link to nothing this
/// build has — opens the card, as every shelf does.
void openSlotCard(
  BuildContext context,
  ExploreHost host,
  ExploreSection section,
  List<Pill> cards,
  Pill pill, {
  SlotOpens? opens,
}) {
  final SlotScope? scope = context.getInheritedWidgetOfExactType<SlotScope>();
  final SlotOpens how = opens ?? scope?.opensFor(pill) ?? SlotOpens.card;
  Analytics.capture('slot opened', {
    'card': pill.id,
    'opens': how.name,
    'subject': host.subject ?? 'all',
  });
  switch (how) {
    case SlotOpens.story:
      host.playStory(section, cards, pill, _rectOf(context));
    case SlotOpens.link:
      if (!openSlotLink(context, host, scope?.pick?.link)) {
        host.review(section, cards, pill);
      }
    // A film plays as one (ExploreHost.open); a card reads back the game's
    // own cards and ends there, never Explore's endless deal.
    case SlotOpens.video:
      host.open(section, cards, pill);
    case SlotOpens.card:
      host.review(section, cards, pill);
  }
}

/// Opens where [link] goes: a course, a book, a subject's page, the
/// courses. False where it names nothing this build has.
bool openSlotLink(BuildContext context, ExploreHost host, SlotLink? link) {
  if (link == null) return false;
  switch (link.kind) {
    case SlotLinkKind.course:
      for (final Course c in CourseCatalog.doc.courses) {
        if (c.id == link.id) {
          openCourse(context, c);
          return true;
        }
      }
      return false;
    case SlotLinkKind.book:
      final DateTime now = BetsDay.instance.now;
      for (final CardBook b in booksOf(PillBank.cards, today: now)) {
        if (b.id == link.id) {
          unawaited(
            openBookPage(
              context,
              host.app,
              b,
              weekly: bookOfTheWeek(PillBank.cards, now),
              from: 'slot',
            ),
          );
          return true;
        }
      }
      return false;
    case SlotLinkKind.subject:
      final String? name = kTopics[link.id]?.name;
      if (name == null) return false;
      host.openSubject(name);
      return true;
    case SlotLinkKind.courses:
      final bool known = kMixSubjects.any((m) => m.key == link.id);
      openCourses(context, subject: known ? link.id : null);
      return true;
  }
}

/// The slot as a cover: what it is, the card (or the cards, one a row)
/// in the first one's colour, and the one button that opens it.
class SlotCover extends StatelessWidget {
  const SlotCover({
    super.key,
    required this.host,
    required this.section,
    required this.cards,
    required this.format,
  });

  final ExploreHost host;
  final ExploreSection section;
  final List<Pill> cards;
  final SlotFormat format;

  SlotOpens get _opens => switch (format) {
    SlotFormat.story => SlotOpens.story,
    SlotFormat.video => SlotOpens.video,
    SlotFormat.link => SlotOpens.link,
    SlotFormat.card || SlotFormat.quiz => SlotOpens.card,
  };

  IconData get _icon => switch (format) {
    SlotFormat.video => Icons.play_arrow_rounded,
    SlotFormat.story => Icons.auto_stories_rounded,
    SlotFormat.link => Icons.arrow_outward_rounded,
    SlotFormat.card || SlotFormat.quiz => Icons.style_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final String lang = host.language;
    final Pill first = cards.first;
    final BetInk ink = BetInk.of(context, first, BetTone.subject);
    final SlotScope? scope = SlotScope.maybeOf(context);
    final SlotHeight height = scope?.height ?? SlotHeight.standard;
    final double least = math.max(0, slotLeast(context, height) - 40);
    final String title = scope?.text('title', lang) ?? l.slotTitle;
    final String? subtitle = scope?.text('subtitle', lang);
    final String? line = scope?.text('line', lang);
    final String button =
        scope?.text('button', lang) ??
        switch (format) {
          SlotFormat.video => l.slotWatch,
          SlotFormat.story => l.fiveStart,
          _ => l.slotOpen,
        };
    final (double qMax, int qLines) = switch (height) {
      SlotHeight.compact => (21.0, 4),
      SlotHeight.standard => (28.0, 5),
      SlotHeight.tall || SlotHeight.hero => (38.0, 7),
    };
    final VideoCard? film = format == SlotFormat.video
        ? videoCardOf(first)
        : null;

    final Widget head = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: BetKicker(title, color: ink.ink)),
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ink.fill,
                shape: BoxShape.circle,
              ),
              child: Icon(_icon, size: 16, color: ink.ink),
            ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 10),
          Text(
            subtitle,
            key: const ValueKey('slot-subtitle'),
            style: AppText.body(
              size: 14,
              weight: FontWeight.w600,
              height: 1.35,
              color: ink.sub,
            ),
          ),
        ],
      ],
    );

    Widget subject(Pill p) => Row(
      children: [
        CardMark(pill: p, size: 14, ink: ink.mark),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            l.subjectOf(p.topic).toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppText.label(
              size: 10.5,
              spacing: 1.3,
              color: ink.ink.withValues(alpha: 0.72),
            ),
          ),
        ),
      ],
    );

    final Widget middle;
    if (cards.length == 1) {
      middle = Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (film != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: AspectRatio(
                  aspectRatio: height == SlotHeight.compact ? 2.2 : 1.5,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        film.posterFor(lang),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => ColoredBox(color: ink.fill),
                      ),
                      Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.38),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.play_arrow_rounded,
                            size: 34,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            subject(first),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, box) => Text(
                first.question,
                key: ValueKey('slot-question-${first.id}'),
                style: questionStyle(
                  questionSizeFor(
                    context,
                    first.question,
                    box.maxWidth,
                    max: qMax,
                    min: 18,
                    lines: qLines,
                  ),
                  ink.ink,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      // A few cards: one a row, each opened on its own; the button opens
      // the first.
      middle = Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (int i, Pill p) in cards.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              Semantics(
                button: true,
                child: GestureDetector(
                  key: ValueKey('slot-row-${p.id}'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    BetFeel.tick();
                    openSlotCard(
                      context,
                      host,
                      section,
                      cards,
                      p,
                      opens: _rowOpens(scope, p),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    decoration: BoxDecoration(
                      color: ink.fill,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              subject(p),
                              const SizedBox(height: 4),
                              Text(
                                p.question,
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                                style: questionStyle(
                                  height == SlotHeight.compact ? 15 : 17,
                                  ink.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Icon(
                          videoCardOf(p) != null
                              ? Icons.play_arrow_rounded
                              : Icons.chevron_right_rounded,
                          size: 22,
                          color: ink.sub,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    final Widget foot = Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Builder(
            builder: (context) => BetButton(
              key: const ValueKey('slot-open'),
              label: button,
              ink: ink,
              height: 50,
              expand: true,
              onTap: () {
                BetFeel.lay();
                openSlotCard(
                  context,
                  host,
                  section,
                  cards,
                  first,
                  opens: _rowOpens(scope, first) ?? _opens,
                );
              },
            ),
          ),
          if (line != null) ...[
            const SizedBox(height: 8),
            Center(
              child: Text(
                line,
                key: const ValueKey('slot-line'),
                textAlign: TextAlign.center,
                style: AppText.body(size: 12, color: ink.sub),
              ),
            ),
          ],
        ],
      ),
    );

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3,
      child: Container(
        key: const ValueKey('slot-cover'),
        decoration: BoxDecoration(
          color: ink.ground,
          borderRadius: BorderRadius.circular(26),
          border: ink.edge,
        ),
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: SlotSpread(
          least: least,
          balance: least > 0,
          children: [head, middle, foot],
        ),
      ),
    );
  }

  /// What a card's own `opens` says, where the pick names one for it.
  SlotOpens? _rowOpens(SlotScope? scope, Pill p) {
    for (final (String id, SlotOpens? o) in scope?.pick?.named ?? const []) {
      if (id == p.id && o != null) return o;
    }
    return format == SlotFormat.quiz ? null : _opens;
  }
}
