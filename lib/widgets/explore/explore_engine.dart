/// Explore as a list of sections: which ones the reader is shown, and the
/// slivers that draw them.
///
/// The list is the remote document's (its `explore` part, docs/REMOTE.md),
/// or, when the document has none, the build's own
/// (lib/explore/blocks/core/own_explore.dart) — the same list, drawn by the
/// same code, so the floor and any document the server sends are never two
/// Explores. Each section is kept item by item: one this build cannot read,
/// aimed at somebody else, drawn by a block it does not know, or with
/// nothing to show is passed over, and the rest of the list stands.
///
/// What is drawn is drawn lazily. Which sections have anything to show is
/// asked of every block on each build — cheap, since a block only returns
/// the description of what it would draw — so the shelves can be numbered
/// in the order the reader meets them; the sections themselves are built,
/// laid out and painted only as they come near the screen.
library;

import 'package:flutter/widgets.dart';

import '../motion.dart' show Motion;
import 'card_tiles.dart' show PageOf;
import 'section_look.dart';

import '../../explore/blocks/core/layout.dart';
import '../../explore/blocks/core/own_explore.dart';
import '../../explore/catalogue.dart';
import '../../explore/explore_block.dart';
import '../../remote/remote.dart';
import '../dress.dart' show margins, Pad;

/// The sections of [config]'s `explore` part, in order, or the build's own
/// when the part is missing, null, or has no list of sections. A section
/// that cannot be read, or whose id an earlier one already took, is left
/// out; the others stand.
List<ExploreSection> exploreSections(RemoteConfig config) {
  if (identical(config, _readFrom)) return _read;
  _readFrom = config;
  return _read = _sectionsOf(config.part('explore'));
}

RemoteConfig? _readFrom;
List<ExploreSection> _read = const [];

List<ExploreSection> _sectionsOf(Map<String, Object?> part) {
  final Object? list = part['sections'];
  return list is List ? _sectionsIn(list) : kOwnExplore;
}

List<ExploreSection> _sectionsIn(List<Object?> list) {
  final Set<String> ids = {};
  return List.unmodifiable([
    for (final Object? raw in list)
      if (raw is Map<String, Object?>)
        if (_sectionOf(raw) case final ExploreSection section
            when ids.add(section.id))
          section,
  ]);
}

/// The pages of [config]'s `explore` part, in order, or the build's own when
/// the part names none (`pages` missing); an empty list is no page at all.
List<ExplorePage> explorePages(RemoteConfig config) {
  if (identical(config, _pagesFrom)) return _pages;
  _pagesFrom = config;
  final Object? list = config.part('explore')['pages'];
  if (list is! List) return _pages = kOwnExplorePages;
  final Set<String> ids = {};
  return _pages = List.unmodifiable([
    for (final Object? raw in list)
      if (raw is Map<String, Object?>)
        if ((raw['id'], raw['sections'])
            case (final String id, final List<Object?> sections)
            when id.isNotEmpty && ids.add(id))
          ExplorePage(id: id, sections: _sectionsIn(sections), json: raw),
  ]);
}

RemoteConfig? _pagesFrom;
List<ExplorePage> _pages = const [];

/// The page of Explore that [section]'s See all goes to on [host]
/// (`"page": "learn"`), its chip lit and everything of its kind under it;
/// null where the section names none, or one the document does not have, or
/// on a subject's page, whose own list is narrower than that one: the shelf
/// then opens its own.
String? seeAllPage(ExploreHost host, ExploreSection section) {
  final String? id = section.get<String>('page');
  if (id == null || host.subject != null || host.page == id) return null;
  return explorePages(Remote.config).any((p) => p.id == id) ? id : null;
}

ExploreSection? _sectionOf(Map<String, Object?> json) {
  try {
    return ExploreSection.fromJson(json);
  } on FormatException {
    return null;
  }
}

/// One section as Explore draws it: its block, the room above it, and its
/// place among the shelves.
@immutable
class ExploreSlot {
  const ExploreSlot({
    required this.section,
    required this.block,
    required this.gap,
    this.position,
  });

  /// The section.
  final ExploreSection section;

  /// The block that draws it.
  final ExploreBlock block;

  /// The room above it, in points.
  final double gap;

  /// Its place among the shelves, 1 for the first; null for a section that
  /// is not a shelf (see [SectionLayout.isShelf]).
  final int? position;
}

/// Whether [section] gives way, on the page being drawn, to a block this
/// build knows (`replacedBy`).
bool isReplaced(ExploreSection section, {bool subjectPage = false}) {
  final String? by = section.replacedBy(subjectPage: subjectPage);
  return by != null && kExploreBlocks.containsKey(by);
}

/// What [host] draws of [sections] for the reader [who] is: the sections
/// aimed at them (`audience`, split by the section's own id), of a block
/// this build knows, drawn on the page the reader is on (a subject's page
/// leaves out what is not about a subject: [ExploreBlock.onSubjectPages]),
/// that have something to show now — in order, each shelf numbered as the
/// reader meets it.
///
/// Every block is asked to draw its section once here and the answer is
/// thrown away: the section is drawn again as it comes into view, so a
/// block that says what it showed as it draws says it then. A block that
/// fails is left out and the failure reported; the page goes on.
List<ExploreSlot> exploreSlots(
  BuildContext context,
  ExploreHost host,
  List<ExploreSection> sections,
  RemoteContext who,
) {
  final List<ExploreSlot> out = [];
  int shelves = 0;
  for (final ExploreSection section in sections) {
    if (!Audience.allows(section.audience, who, salt: section.id)) continue;
    final ExploreBlock? block = kExploreBlocks[section.block];
    if (block == null) continue;
    if (isReplaced(section, subjectPage: host.subject != null)) continue;
    if (host.subject != null &&
        !(section.subjectPages ?? block.onSubjectPages)) {
      continue;
    }
    if (_drawn(context, host, block, section) == null) continue;
    final bool shelf = sectionIsShelf(block);
    out.add(
      ExploreSlot(
        section: section,
        block: block,
        gap: sectionGap(section, block, subjectPage: host.subject != null),
        position: shelf ? ++shelves : null,
      ),
    );
  }
  return out;
}

Widget? _drawn(
  BuildContext context,
  ExploreHost host,
  ExploreBlock block,
  ExploreSection section,
) {
  try {
    final Widget? drawn = block.build(context, host, section);
    return drawn == null ? null : sectionLook(section, drawn);
  } catch (error, stack) {
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'explore',
        context: ErrorDescription(
          'while drawing the section ${section.id} (${section.block})',
        ),
      ),
    );
    return null;
  }
}

/// The sections, as a sliver: each built as it comes near the screen, kept
/// by its id, so a newer list — the same sections moved, one added above —
/// finds the ones already on screen where they were and leaves them there.
///
/// A section that comes or goes while the page is up (a shelf filled once
/// the reader's place is known, one with nothing left to show) opens or
/// closes over [Motion.change] rather than in one frame, the page under it
/// moving up or down with it. A whole new list — a subject picked — is
/// simply drawn.
class ExploreSliver extends StatefulWidget {
  const ExploreSliver({
    super.key,
    required this.host,
    required this.slots,
    this.moves = false,
  });

  /// What the sections are drawn for, and with.
  final ExploreHost host;

  /// Whether a section coming or going while the page is up opens and
  /// closes rather than appearing and vanishing: Explore's own page.
  final bool moves;

  /// The sections to draw, as [exploreSlots] gave them.
  final List<ExploreSlot> slots;

  @override
  State<ExploreSliver> createState() => _ExploreSliverState();
}

/// A section on its way out, drawn where it stood until it has closed.
typedef _Leaving = ({ExploreSlot slot, int at});

class _ExploreSliverState extends State<ExploreSliver> {
  /// The most sections that may come and go at once and still be moved:
  /// more than this is a new page, not a change on this one.
  static const int _fewest = 2;

  final Map<String, _Leaving> _leaving = {};
  final Set<String> _arriving = {};

  static List<ExploreSlot> _listed(List<ExploreSlot> slots) =>
      slots.isNotEmpty && slots.last.block is EndlessBlock
      ? slots.sublist(0, slots.length - 1)
      : slots;

  @override
  void didUpdateWidget(covariant ExploreSliver old) {
    super.didUpdateWidget(old);
    if (!widget.moves ||
        !identical(old.host, widget.host) ||
        old.host.subject != widget.host.subject ||
        Motion.still(context)) {
      _leaving.clear();
      _arriving.clear();
      return;
    }
    final List<ExploreSlot> before = _listed(old.slots);
    // A newer document is a new page, drawn at once: its sections are read
    // afresh. Only the same document's sections coming and going — a shelf
    // with something to show now, or nothing more — are moved.
    final Map<String, ExploreSection> had = {
      for (final ExploreSlot s in before) s.section.id: s.section,
    };
    final List<ExploreSlot> after = _listed(widget.slots);
    final bool sameDocument =
        after.any((s) => had.containsKey(s.section.id)) &&
        after.every(
          (s) =>
              !had.containsKey(s.section.id) ||
              identical(had[s.section.id], s.section),
        );
    if (!sameDocument) {
      _leaving.clear();
      _arriving.clear();
      return;
    }
    final Set<String> now = {
      for (final ExploreSlot s in _listed(widget.slots)) s.section.id,
    };
    final Set<String> was = {for (final ExploreSlot s in before) s.section.id};
    final List<String> gone = [
      for (final String id in was)
        if (!now.contains(id) && !_leaving.containsKey(id)) id,
    ];
    final List<String> come = [
      for (final String id in now)
        if (!was.contains(id)) id,
    ];
    // A section back before it had finished going simply stays.
    _leaving.removeWhere((id, _) => now.contains(id));
    if (gone.length + come.length > _fewest) {
      _leaving.clear();
      _arriving.clear();
      return;
    }
    for (int i = 0; i < before.length; i++) {
      final String id = before[i].section.id;
      if (gone.contains(id)) _leaving[id] = (slot: before[i], at: i);
    }
    _arriving.addAll(come);
  }

  void _gone(String id) {
    if (!mounted || !_leaving.containsKey(id)) return;
    setState(() => _leaving.remove(id));
  }

  @override
  Widget build(BuildContext context) {
    final ExploreHost host = widget.host;
    final List<ExploreSlot> slots = widget.slots;
    // A section that goes on without an end can only stand last; it is
    // drawn after the others, as a sliver of its own.
    final ExploreSlot? endless =
        slots.isNotEmpty && slots.last.block is EndlessBlock
        ? slots.last
        : null;
    final List<ExploreSlot> listed = [..._listed(slots)];
    final Set<String> leaving = {};
    for (final _Leaving l in [
      ..._leaving.values,
    ]..sort((a, b) => a.at.compareTo(b.at))) {
      listed.insert(l.at.clamp(0, listed.length), l.slot);
      leaving.add(l.slot.section.id);
    }
    final Map<String, int> at = {
      for (int i = 0; i < listed.length; i++) listed[i].section.id: i,
    };
    final Widget list = SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, i) {
          final String id = listed[i].section.id;
          final Widget slot = _Slot(
            host: host,
            slot: listed[i],
            phase: leaving.contains(id)
                ? _Phase.leaving
                : _arriving.contains(id)
                ? _Phase.arriving
                : _Phase.standing,
            onGone: () => _gone(id),
            onCome: () => _arriving.remove(id),
          );
          return KeyedSubtree(key: ValueKey('section-$id'), child: slot);
        },
        childCount: listed.length,
        findChildIndexCallback: (Key key) {
          if (key is! ValueKey<String>) return null;
          return at[key.value.substring('section-'.length)];
        },
      ),
    );
    if (endless == null) return PageOf(subject: host.subject, child: list);
    final Widget group = SliverMainAxisGroup(
      slivers: [
        list,
        SliverPadding(
          padding: margins(context, EdgeInsets.only(top: endless.gap)),
          sliver: (endless.block as EndlessBlock).sliver(
            context,
            host,
            endless.section,
          ),
        ),
      ],
    );
    return PageOf(subject: host.subject, child: group);
  }
}

/// Where a section is in its life on the page.
enum _Phase { arriving, standing, leaving }

/// One section on the page: the room above it, and what its block draws,
/// watched for whether it is on screen when it is a shelf. Opens from
/// nothing when it comes after the page was drawn, and closes to nothing,
/// still showing what it last drew, when it goes.
class _Slot extends StatefulWidget {
  const _Slot({
    required this.host,
    required this.slot,
    required this.phase,
    required this.onGone,
    required this.onCome,
  });

  final ExploreHost host;
  final ExploreSlot slot;
  final _Phase phase;
  final VoidCallback onGone;
  final VoidCallback onCome;

  @override
  State<_Slot> createState() => _SlotState();
}

class _SlotState extends State<_Slot> with SingleTickerProviderStateMixin {
  late final AnimationController _open = AnimationController(
    vsync: this,
    duration: Motion.change,
    value: widget.phase == _Phase.arriving ? 0 : 1,
  );
  late final Animation<double> _eased = CurvedAnimation(
    parent: _open,
    curve: Motion.curve,
    reverseCurve: Curves.easeInOutCubic,
  );

  /// What the block last drew, for a section closing after its block has
  /// nothing more to draw.
  Widget? _last;

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(covariant _Slot old) {
    super.didUpdateWidget(old);
    if (old.phase != widget.phase) _follow();
  }

  void _follow() {
    switch (widget.phase) {
      case _Phase.arriving:
        _open.forward().whenCompleteOrCancel(() {
          if (_open.value == 1) widget.onCome();
        });
      case _Phase.standing:
        if (_open.value < 1) _open.forward();
      case _Phase.leaving:
        _open.reverse().whenCompleteOrCancel(() {
          if (mounted && _open.value == 0) widget.onGone();
        });
    }
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ExploreSlot slot = widget.slot;
    final Widget? fresh = widget.phase == _Phase.leaving
        ? null
        : _drawn(context, widget.host, slot.block, slot.section);
    if (fresh != null) _last = fresh;
    final Widget? drawn =
        fresh ?? (widget.phase == _Phase.leaving ? _last : null);
    final Widget body;
    if (drawn == null) {
      body = const SizedBox.shrink();
    } else {
      final Widget watched =
          sectionIsShelf(slot.block) && widget.phase != _Phase.leaving
          ? widget.host.watch(slot.section, drawn)
          : drawn;
      body = slot.gap <= 0
          ? watched
          : Pad(
              padding: EdgeInsets.only(top: slot.gap),
              child: watched,
            );
    }
    if (Motion.still(context)) return body;
    // The same widgets at rest and on the move, so a section never builds
    // again for having come or gone; clipped only while it opens or closes,
    // so a shelf's glow may spill at rest as it always has.
    return AnimatedBuilder(
      animation: _eased,
      builder: (context, child) {
        final double v = _eased.value.clamp(0.0, 1.0);
        return ClipRect(
          clipBehavior: v < 1 ? Clip.hardEdge : Clip.none,
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: v,
            child: Opacity(opacity: v, child: child),
          ),
        );
      },
      child: body,
    );
  }
}
