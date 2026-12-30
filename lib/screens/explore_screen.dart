import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../courses/course_catalog.dart';
import '../courses/course_progress.dart';
import '../goals/goal_progress.dart';
import '../l10n/l10n.dart';

import '../data/card_pages.dart';
import '../data/local_cards.dart';
import '../data/pills_repository.dart';
import '../data/topics.dart' show inkOn, kThinkingWhite, legibleOn;
import '../data/video_cards.dart';
import '../explore/blocks/bets/bet_host.dart';
import '../explore/blocks/core/quick_games_block.dart'
    show QuickGame, kQuickGames;
import '../explore/blocks/core/goal_block.dart' show withAimShelf;
import '../explore/catalogue.dart' show kExploreBlocks;
import '../data/pill_bank.dart' show PillBank;
import '../data/profile_marks.dart' show ProfileMarks;
import '../data/book_areas.dart' show favouring;
import '../data/books.dart' show CardBook, booksOf;
import '../data/next_cards.dart' show kFlowForYou;
import '../data/skills.dart' show Skill;
import '../explore/blocks/core/books_block.dart'
    show BookCover, openBookPage, openLibrary;
import '../widgets/foot_fade.dart';
import '../widgets/training.dart' show pickedSkills;
import 'skills_hub_screen.dart' show SkillScreen;
import '../explore/daily_rows.dart';
import '../explore/explore_event.dart';
import '../explore/blocks/core/event_block.dart' show EventWash;
import '../widgets/explore/section_look.dart' show colourOf;
import '../explore/blocks/core/learn_block.dart' show openMiniCourses;
import '../explore/blocks/core/learn_for_block.dart' show learnForSections;
import '../explore/endless_deck.dart';
import '../explore/blocks/core/shelves.dart';
import '../explore/explore_block.dart';
import '../models/pill.dart';
import '../remote/knobs.dart' show RemoteNames;
import '../paths/path_search.dart';
import '../remote/remote.dart';
import '../state/app_state.dart';
import '../state/debug_looks.dart';
import '../state/explore_play.dart';
import '../sync/served.dart';
import '../sync/tally.dart';
import '../sync/trace.dart';
import '../theme.dart';
import '../widgets/explore/explore_engine.dart';
import '../widgets/explore/first_shelves.dart' show CardRow, ShelfFrame;
import '../widgets/explore/search_start.dart';
import '../widgets/pull_refresh.dart';
import '../widgets/explore/section_page.dart';
import '../widgets/explore/story_player.dart';
import '../widgets/premium.dart';
import '../widgets/profile_menu.dart' show ProfileMark;
import '../widgets/share_sheet.dart';
import '../widgets/subject_icon.dart';
import 'area_screen.dart';
import 'deck_viewer_screen.dart';
import 'mix_screen.dart';
import '../analytics.dart';
import '../books/book_player_view.dart' show bookPlayerRoom;
import '../books/resume_dock.dart' show resumeDockRoom;
import '../measure/screens.dart';
import '../measure/shelves.dart';
import '../widgets/hand_glass.dart';
import '../widgets/top_edge.dart';
import '../widgets/video_card.dart' show openVideoCard, videoHeroTag;
import '../widgets/remote_message.dart';

/// Cards nobody dealt you — artboard 72a.
///
/// What was here before was a leaderboard: a ranked list, two rows of chips
/// and every card reduced to a thin grey row. Nothing about it looked like
/// this app. The colour, the card as an object and the question are the
/// product, and a ranked list throws all three away — so this is shelves
/// instead, each with a reason for existing written under its name, and the
/// cards on them are cards.
///
/// The subject row across the top narrows every shelf at once. The search
/// button opens a field over the whole pool, which is the one thing a
/// ranked list was better at and the reason it is still here.
///
/// The one ranking that came back is the top of the week and of the month,
/// because it is the one with something true to rank by: what readers
/// liked, saved and said, counted across everyone. It is numbered, since a
/// top that does not say which is first is not one — but the cards stay
/// cards, each standing on its number.
///
/// Which shelves there are, in what order, called what and for whom is the
/// server's to say: the page is a list of sections, each drawn by a block
/// (lib/explore/), read from the remote document's `explore` part, and the
/// build's own list when the document says nothing — the shelves above, as
/// they always were. The screen is what every block is handed to do what a
/// shelf does ([ExploreHost]): open a card, record an answer, count what
/// was shown.
class ExploreScreen extends StatefulWidget {
  final AppState app;

  /// Takes the reader to the Today tab: the streak by the title, and the
  /// panel of the day at the top of the page, send a tap there.
  final VoidCallback? onToday;

  const ExploreScreen({super.key, required this.app, this.onToday});

  @override
  State<ExploreScreen> createState() => ExploreScreenState();
}

/// The Explore screen, and the host every section on it is drawn for.
class ExploreScreenState extends State<ExploreScreen>
    implements ExploreShelfHost, BetHost {
  final TextEditingController _field = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _list = ScrollController();

  /// The subject's display name, or null for all of them.
  String? _subject;

  /// The page of its own Explore stands on (`explore.pages`: Books &
  /// courses), by its id, or null. A subject and a page are never lit at
  /// once: each is one chip of the same row.
  String? _page;

  /// Whether the head has gone all the way up, the cards running under the
  /// status bar: the soft edge there then reaches a little below it, as it
  /// cannot while the subjects' row is in view, which it would blur.

  bool _searching = false;
  String _query = '';

  /// A kind of card picked under the empty search field: its cards are
  /// listed until something is typed or the kind is let go.
  CardKind? _kind;

  /// Each scroll of the shelves, for the shelves watched on screen. The
  /// head is the list's first row: it goes up with the cards and is there
  /// again only at the top, where a tap on Explore's tab brings the list
  /// back ([toTop]).
  bool _headFollows(ScrollNotification n) => _sight.scrolled(n);

  /// What the shelves put in front of the reader in each stay on the tab.
  final ShelfSight _sight = ShelfSight();
  late final ShelfStay _stay = ShelfStay(
    _sight,
    // A new stay: the shelves built already are built again, so what is on
    // them is counted for this stay too.
    onArrive: () {
      if (mounted) setState(() {});
    },
  );

  /// The shelves' places on the page, by section, as last numbered.
  Map<String, int> _positions = const {};

  /// True while the engine asks every block what it would draw: a card a
  /// block names then is not on screen, and is not counted as shown.
  bool _probing = false;

  @override
  late final ExploreShelves shelves = ExploreShelves(widget.app);

  @override
  void initState() {
    super.initState();
    // Nothing to read before the reader is signed in; the call says so
    // itself, and main asks again once they are.
    Tallies.instance.refresh();
    Served.instance.explore();
    // What was played on the shelves earlier today: the points left, the
    // bets laid, the guesses set.
    ExplorePlay.instance.load();
    _list.addListener(_scrolled);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _stay.watch(ScreenPresence.maybeOf(context));
  }

  /// Explore read again from the server, whatever its age: the pull at
  /// the top of the page.
  Future<void> _reload() async {
    // The tick a pull-to-refresh lands with, as a feed's does: the pull was
    // far enough, and the page is coming again.
    HapticFeedback.mediumImpact();
    final Set<String> shownBefore = {
      for (final String s in _shown) s.substring(s.indexOf(':') + 1),
    };
    await Future.wait([
      Served.instance.explore(force: true),
      Tallies.instance.refresh(force: true),
    ]);
    if (!mounted) return;
    // A new round: the shelves that turn with the day turn again, and the
    // feed is laid in another order, what was read left out.
    shelves.nextRound();
    final int fresh = _freshInFeed(shownBefore);
    Analytics.capture('explore refreshed', {
      'round': shelves.round,
      'fresh': fresh,
    });
    setState(() {});
    // New cards are seen at the top: they need no line saying so (the
    // owner). Only a pull that brings nothing new is told, or it would look
    // as if it had not worked.
    if (fresh > 0) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          key: const ValueKey('explore-fresh'),
          content: Text(context.l10n.exploreUpToDate),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  /// How many of the first cards the feed now lays were not on screen
  /// before the pull: what the reader will find new at the top of it. Said,
  /// not invented: a reader who has seen them all is told so.
  int _freshInFeed(Set<String> shownBefore) {
    final ExploreSection? feed = exploreSections(Remote.config)
        .where((s) => s.block == 'feed')
        .firstOrNull;
    if (feed == null) return 0;
    shelves.begin(subject: _subject, language: language);
    return shelves
        .cardsFor(feed)
        .where((p) => !isRead(p) && reachesReader(p, widget.app.place))
        .take(12)
        .where((p) => !shownBefore.contains(p.id))
        .length;
  }

  /// What the server found for the query being typed, and for which query,
  /// so a slow answer to an old query never lands under a new one.
  List<Pill>? _serverHits;
  String _serverHitsFor = '';

  /// A search is said once the reader stops typing, not at every letter —
  /// and only what shape it had: how long, and how much it found. What was
  /// typed stays on the phone.
  Timer? _searchSettle;

  void _typed(String q) {
    setState(() {
      _query = q;
      if (q.trim().isNotEmpty) _kind = null;
    });
    _searchSettle?.cancel();
    if (q.trim().isEmpty) return;
    // The phone answers at once from the bank it holds; the server, which
    // holds the newest bank, answers a moment after the typing stops, and
    // its answer replaces the phone's for the same query.
    _searchSettle = Timer(const Duration(milliseconds: 500), () async {
      final String asked = q.trim();
      final List<Pill>? hits = await Served.instance.search(asked);
      if (!mounted || _query.trim() != asked) return;
      if (hits != null) {
        setState(() {
          _serverHits = hits;
          _serverHitsFor = asked;
        });
      }
      if (!Analytics.ready) return;
      final List<PathFound> paths = pathsFound(asked, widget.app, context.l10n);
      Analytics.capture('explore searched', {
        'query_length': asked.length,
        'words': asked.split(RegExp(r'\s+')).length,
        'results': _cardsFor(asked, paths).length,
        'paths': paths.length,
      });
    });
  }

  @override
  void dispose() {
    _stay.dispose();
    _searchSettle?.cancel();
    _field.dispose();
    _focus.dispose();
    _list.dispose();
    shelves.topMonth.dispose();
    super.dispose();
  }

  /// Back to the top of the shelves, where the head is: Explore's tab
  /// tapped again, as an app's tab does on iOS.
  void toTop() {
    if (!_list.hasClients || _list.offset <= 0) return;
    _list.animateTo(
      0,
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
    );
  }

  /// Puts the shelves back the way the tab opens: every subject, no search,
  /// scrolled to the top. The finished day's button promises today's best,
  /// and a tab still filtered to Cinema from last week would break it.
  void showBest() {
    _field.clear();
    _focus.unfocus();
    setState(() {
      _subject = null;
      _page = null;
      _searching = false;
      _query = '';
      _kind = null;
    });
    if (_list.hasClients) _list.jumpTo(0);
  }

  /// A card of today's shelf, tapped on the home screen: the shelves put
  /// back the way the tab opens, and the card opened among the shelf it
  /// came from, exactly as a tap on it here opens it. The widget's shelf
  /// can be a step ahead of this one — it leaves out what was read since
  /// this morning, and a widget that has not heard from the app since
  /// midnight picked its own — so a card that is not on the shelf here
  /// opens first, with the shelf after it.
  void openFromWidget(String pillId) {
    _sight.forgetTouch();
    showBest();
    shelves.begin(subject: _subject, language: language);
    final List<Pill> shelf = shelves.today;
    final int at = shelf.indexWhere((p) => p.id == pillId);
    final Pill? card = at >= 0
        ? shelf[at]
        : Served.instance.lastExplore?.today
                  .where((p) => p.id == pillId)
                  .firstOrNull ??
              pillById(pillId);
    if (card == null) return;
    _open(at >= 0 ? shelf : [card, ...shelf], card);
  }

  /// What the shelves put in front of the reader, once per card per shelf
  /// for as long as the tab lives: a card shown and not opened is a thing
  /// the dealer can learn from, the way a feed learns from what you
  /// scrolled past. Only while the reader is looking: the tab is built
  /// beside Today before anyone opens it, and a card on a shelf nobody had
  /// looked at was being counted as passed over.
  final Set<String> _shown = {};

  /// How far down the shelves the reader went, in tenths, said once per
  /// tenth per visit: what a feed calls depth, and the difference between
  /// a reader who found the top list and one who never saw it.
  final Set<int> _depths = {};

  void _scrolled() {
    if (!_list.hasClients) return;
    final ScrollPosition pos = _list.position;
    if (pos.maxScrollExtent <= 0) return;
    final int tenth = (pos.pixels / pos.maxScrollExtent * 10)
        .clamp(0, 10)
        .round();
    if (!_depths.add(tenth)) return;
    Trace.instance.note('explore scrolled', {'depth': tenth * 10});
  }

  /// A card a shelf built, which is a card it showed. [on] is the shelf it
  /// sits on, where that is not the name it is noted under.
  void _seen(String shelf, Pill pill, {String? on}) {
    if (_probing || !_sight.looking) return;
    _sight.tile(on ?? shelf, pill.id);
    if (!_shown.add('$shelf:${pill.id}')) return;
    // A free card on a shelf has its page fetched the first time its tile
    // is in sight, so the card opens whole, as a deck's next card does.
    if (pill.hasPage) CardPages.instance.warm([pill]);
    Trace.instance.note('card shown', {'pill_id': pill.id, 'shelf': shelf});
  }

  // ── What a section may do ─────────────────────────────────────────────

  @override
  AppState get app => widget.app;

  @override
  String get language => Localizations.localeOf(context).languageCode;

  @override
  String? get subject => _subject;

  @override
  String? get page => _lit?.id;

  /// The page in view, as the document gives it now: none when a newer one
  /// has taken it away.
  ExplorePage? get _lit =>
      _page == null ? null : _pages.where((p) => p.id == _page).firstOrNull;

  /// The pages this reader has a chip for.
  List<ExplorePage> get _pages => [
    for (final ExplorePage p in explorePages(Remote.config))
      if (Audience.allows(
        p.audience,
        widget.app.remoteContext(language),
        salt: p.id,
      ))
        p,
  ];

  @override
  List<Pill> cardsFor(ExploreSection section, {int? limit}) =>
      shelves.cardsFor(section, limit: limit);

  @override
  bool isRead(Pill pill) => widget.app.seenIds.contains(pill.id);

  /// A card opened from a shelf; a film played out of its tile on the
  /// shelf it was tapped on.
  @override
  void open(ExploreSection section, List<Pill> shelf, Pill pill) {
    final VideoCard? film = videoCardOf(pill);
    if (film != null) {
      _playFilm(film, pill, from: videoHeroTag(film, section.id));
      return;
    }
    _open(shelf, pill, title: section.title(language));
  }

  /// A game's cards read back from its result: those cards and no more,
  /// counted out of how many, ending on the card that says they are done.
  /// [open] deals on after a shelf's row (EndlessDeal), which is right for
  /// a shelf and wrong here: "See the why" after the day's challenge used
  /// to run on into Explore's endless cards instead of stopping at the
  /// day's own.
  @override
  void review(ExploreSection section, List<Pill> cards, Pill pill) {
    final List<Pill> deck = [
      for (final Pill p in cards)
        if (videoCardOf(p) == null) p,
    ];
    if (deck.isEmpty) return;
    _sight.opened();
    openDeckViewer(
      context,
      widget.app,
      deck,
      _reviewTitle(section),
      initialIndex: math.max(0, deck.indexOf(pill)),
      countsAsRead: true,
      source: 'explore review',
    );
  }

  /// What stands over a game's cards read back: the day's challenge by its
  /// name (owner, 23 December 2026: it said "Explore"), a game by its own.
  String _reviewTitle(ExploreSection section) {
    final l = context.l10n;
    if (section.block == 'three') return l.fiveTitle;
    for (final QuickGame game in kQuickGames) {
      if (section.id.endsWith('-${game.key}')) return game.title(l);
    }
    return section.title(language) ??
        ShelfFrame.touched ??
        _subject ??
        l.tabExplore;
  }

  @override
  void openDue(ExploreSection section, List<Pill> shelf, Pill pill) =>
      _openDue(shelf, pill);

  @override
  void playStory(
    ExploreSection section,
    List<Pill> shelf,
    Pill pill,
    Rect? from,
  ) => _playStory(shelf, pill, from);

  @override
  Future<void> commit(Pill pill, String response) => _commit(pill, response);

  /// A bet laid on a shelf, with how sure the reader said they were: the
  /// card's answer, recorded as the card records one with its step of how
  /// sure, so a bet counts towards how sure against how right.
  @override
  Future<void> commitSure(Pill pill, String response, int confidence) =>
      _commit(pill, response, confidence: confidence);

  /// A card's answer shown on a shelf without being given — two figures
  /// compared, a number closed in on, a claim the time ran out on — is
  /// read: the day must never deal it with its answer already known, and
  /// an answer given to it later, knowing it, is not taken.
  @override
  void revealed(ExploreSection section, Pill pill) =>
      widget.app.markRevealed(pill.id);

  @override
  Future<void> lean(Pill pill, int side, int confidence) =>
      _lean(pill, side, confidence);

  @override
  void seen(ExploreSection section, Pill pill) => _seen(section.id, pill);

  @override
  void seenAs(ExploreSection section, String shelf, Pill pill) =>
      _seen(shelf, pill, on: section.id);

  /// One shelf, watched for whether it is on screen: noted under its
  /// section's id, the name its cards are noted under, and numbered as the
  /// reader meets it on the page.
  @override
  Widget watch(ExploreSection section, Widget child) => ShelfWatch(
    key: ValueKey('watch-${section.id}'),
    sight: _sight,
    shelf: section.id,
    position: _positions[section.id] ?? 0,
    child: child,
  );

  /// The plans, through the same door every locked thing opens: it says
  /// which door it was, and a reader who has Astute+ already goes nowhere.
  @override
  void openPlans(String from) =>
      requirePlus(context, widget.app, () {}, source: from);

  /// A door of the row at the top, tapped: the page its shelf's See all
  /// opens.
  void _openDoor(String door) {
    Analytics.capture('explore door opened', {'door': door});
    // What is opened from there was not opened from a shelf.
    _sight.forgetTouch();
    switch (door) {
      case 'books':
        openLibrary(context, widget.app);
      case 'courses':
        openMiniCourses(context, widget.app);
    }
  }

  /// A subject chosen from a section, as its chip at the top chooses it —
  /// the lit one again clears it — and the page taken back to its top,
  /// where the narrowed shelves begin.
  @override
  void openSubject(String subject) {
    _narrow(subject == _subject ? null : subject);
    _rise();
  }

  /// A page of Explore of its own, opened from a shelf as its chip opens it.
  @override
  void openPage(String page) {
    _turnTo(page);
    _rise();
  }

  /// Every shelf narrowed to [subject], or to none.
  void _narrow(String? subject) {
    Analytics.capture('explore filtered', {'subject': subject ?? 'all'});
    setState(() {
      _subject = subject;
      _page = null;
    });
  }

  /// Explore on its page [page]; on itself again when that is the one in
  /// view.
  void _turnTo(String page) {
    final String? next = page == _page ? null : page;
    Analytics.capture('explore page opened', {'page': next ?? 'all'});
    // What is opened from there was not opened from a shelf of this page.
    _sight.forgetTouch();
    setState(() {
      _page = next;
      _subject = null;
    });
  }

  /// Back to the top, where another page begins.
  void _rise() {
    if (!_list.hasClients) return;
    _list.animateTo(
      0,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  /// The Today tab, from the panel of the day or the streak by the title.
  @override
  void openToday() {
    Analytics.capture('explore today opened');
    widget.onToday?.call();
  }

  /// A section on a page of its own, drawn for this same host: a game from
  /// the quick games, opened from the shelf a finger was last on.
  @override
  void openSection(ExploreSection section) {
    _sight.opened();
    Analytics.capture('explore section opened', {
      'shelf': section.id,
      'block': section.block,
    });
    Navigator.of(context).push(
      AstuteRoute<void>(
        builder: (_) => ExploreSectionPage(host: this, section: section),
      ),
    );
  }

  /// A screen a section draws for itself — Sixty seconds on the whole
  /// screen, out of its tile — counted and said as a page a section opens
  /// is, under the same names, so the numbers of the two stay one series.
  @override
  void openScreen(ExploreSection section, Route<void> route) {
    _sight.opened();
    Analytics.capture('explore section opened', {
      'shelf': section.id,
      'block': section.block,
    });
    Navigator.of(context).push(route);
  }

  /// Something done in a section that nothing else records — a reaction, a
  /// bet, a stance — said as one event for every block, named by what the
  /// block calls it.
  @override
  void note(ExploreSection section, String event, Map<String, Object?> facts) =>
      Analytics.capture('explore noted', {
        ...facts,
        'shelf': section.id,
        'block': section.block,
        'noted': event,
      });

  @override
  Widget build(BuildContext context) {
    // The status bar's room, at least 12 where there is none (a browser).
    // The head stands in it at the top of the shelves; scrolled down, it
    // goes up with the cards, and they run on under the time and the
    // battery to the top of the screen, as Instagram's Explore does.
    final double top = math.max(MediaQuery.paddingOf(context).top, 12);
    if (_searching) {
      // Searching, the head stays: the field is what the reader is using.
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(height: top),
          Pad(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: _Head(
              field: _field,
              focus: _focus,
              onCloseSearch: () {
                Analytics.capture('explore search closed', {
                  'had_query': _query.trim().isNotEmpty,
                });
                _closeSearch();
              },
              onChanged: _typed,
            ),
          ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: true,
              child: FootFade(child: _found(context)),
            ),
          ),
        ],
      );
    }
    return ListenableBuilder(
      // The counts, what the reader has read — a card read here is marked
      // where it sits as soon as the reader is back on its shelf — and a
      // newer remote document, whose sections are drawn the moment it is
      // taken up.
      listenable: Listenable.merge([
        Tallies.instance,
        Served.instance,
        // The reader's goal among it: picked on the profile, its shelf is
        // here at once (withAimShelf).
        widget.app,
        // What to learn's look, as the developer tools pick it: E's shelf
        // of the week's skill comes and goes with it.
        DebugLooks.learn,
        Remote.revision,
        // Courses published since the build: Learn's shelf has them at once.
        CourseCatalog.revision,
        // A course begun is in Continue as the reader comes back to it, and
        // a lesson done is a step further on its path.
        GoalProgress.instance,
        CourseProgress.instance,
      ]),
      builder: (context, _) => _sections(
        context,
        top: top,
        // One row, as Instagram's Explore is: the lens that opens the
        // search, then the subjects. The tab says where this is; a title
        // said it again.
        head: _SubjectRow(
          selected: _subject,
          page: page,
          pages: _pages,
          language: language,
          onPage: _turnTo,
          onDoor: _openDoor,
          onSearch: () {
            Analytics.capture('explore search opened');
            // What is opened from the search was not opened from a shelf.
            _sight.forgetTouch();
            setState(() => _searching = true);
            _focus.requestFocus();
          },
          // A subject, All, or the lit subject again — the last two both
          // clear it, so the way back is whichever the finger finds first.
          onPick: (name) => _narrow(name == _subject ? null : name),
        ),
      ),
    );
  }

  /// The sections under their [head], a fade where they run under the tab
  /// bar, and one under the status bar, [top] tall, where they run under the
  /// time and the battery, so both are read over a card as over the page.
  Widget _sections(
    BuildContext context, {
    required double top,
    required Widget head,
  }) {
    // Every shelf is worked out afresh for this build, and looked at again
    // once laid out: counts arriving can move every one of them.
    shelves.begin(subject: _subject, language: language);
    _sight.measureSoon();
    final List<ExploreSlot> slots;
    _probing = true;
    try {
      slots = exploreSlots(
        context,
        this,
        // A page of its own is its own list, as the document gives it: the
        // day's rows and the special theme are Explore's.
        _lit?.sections ??
            _withDay(withAimShelf(widget.app, exploreSections(Remote.config))),
        widget.app.remoteContext(language),
      );
    } finally {
      _probing = false;
    }
    _positions = {
      for (final ExploreSlot slot in slots)
        if (slot.position case final int position) slot.section.id: position,
    };

    // Pulled down from its top, Explore is read again from the server, as a
    // feed is: the shelves the server assembled since, and the tallies under
    // them. On an iPhone as iOS pulls (lib/widgets/pull_refresh.dart): the
    // shelves come down and a spinner ticks in the room over them, under
    // the status bar's line; elsewhere Material's disc, below the status
    // bar, where the head stands.
    final bool ios = pullsTheIosWay(context);
    final Widget list = CustomScrollView(
      controller: _list,
      // Always pullable, however short the page.
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        if (ios)
          PagePullSliver(onRefresh: _reload, top: top, color: context.p.ink),
        SliverToBoxAdapter(
          child: ColoredBox(
            key: const ValueKey('explore-head'),
            color: context.p.surface,
            child: Pad(
              padding: EdgeInsets.only(top: top),
              child: SizedBox(height: _headRow, child: head),
            ),
          ),
        ),
        // A message from the server, when one is due on Explore, over the
        // shelves of every subject (lib/widgets/remote_message.dart).
        if (_subject == null && page == null)
          SliverToBoxAdapter(
            child: RemoteMessageSlot(
              app: widget.app,
              place: 'explore',
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
            ),
          ),
        SliverPadding(
          // The foot also clears the small player while a book plays.
          padding: margins(
            context,
            EdgeInsets.only(
              bottom:
                  30 +
                  (barGlass ? MediaQuery.paddingOf(context).bottom : 0) +
                  bookPlayerRoom(context) +
                  resumeDockRoom(context, widget.app),
            ),
          ),
          sliver: ExploreSliver(host: this, slots: slots, moves: true),
        ),
      ],
    );

    final Color? wash = page == null ? colourOf(_event?.tint) : null;
    return Stack(
      children: [
        // A special theme's tint, behind the shelves at the top of the page.
        if (wash != null)
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: 560,
            child: EventWash(tint: wash),
          ),
        // The shelves run under the tab bar rather than stopping short of
        // it, so the last one has to say it is not the end.
        FootFade(
          child: NotificationListener<ScrollNotification>(
            onNotification: _headFollows,
            child: ios
                ? KeyedSubtree(
                    key: const ValueKey('explore-refresh'),
                    child: list,
                  )
                : RefreshIndicator(
                    key: const ValueKey('explore-refresh'),
                    color: context.p.ink,
                    backgroundColor: context.p.surfaceRaised,
                    onRefresh: _reload,
                    edgeOffset: top,
                    child: list,
                  ),
          ),
        ),
        // Under the status bar, where the cards run under the time and the
        // battery: they go soft and dissolve into the page towards the top
        // of the screen, strongest at its edge, as a list under a bar is
        // drawn on iOS 26. Exactly the status bar's room and no more: it
        // never reaches over the row of subjects or the cards below the
        // bar's line. Over the head, which is the page's colour, it is not
        // seen.
        Positioned(
          key: const ValueKey('explore-top-edge'),
          left: 0,
          right: 0,
          top: 0,
          height: top,
          child: IgnorePointer(child: TopEdge(ground: context.p.surface)),
        ),
      ],
    );
  }

  /// A commitment made on a shelf: the card's answer, recorded the way the
  /// card itself takes one, and the card counted as read, since its answer
  /// is a tap away and the day should never deal it again.
  Future<void> _commit(Pill pill, String response, {int? confidence}) async {
    // A side taken on a debate is a lean on whichever shelf it was taken,
    // two buttons or a slider: nothing about it is right or wrong.
    if (pill.challenge is TakeASide) {
      Analytics.capture('explore leaned', {
        'pill_id': pill.id,
        'side': int.tryParse(response) ?? response,
        'confidence': ?confidence,
      });
    } else {
      Analytics.capture('explore answered', {
        'pill_id': pill.id,
        'right': ?(pill.challenge.isGraded
            ? pill.challenge.accepts(response)
            : null),
        'confidence': ?confidence,
      });
    }
    await widget.app.recordAnswer(pill.id, response, confidence: confidence);
    await widget.app.markReadElsewhere(pill.id);
  }

  /// The cards that came back open to be answered again, as they do from
  /// the finished day.
  void _openDue(List<Pill> shelf, Pill pill) {
    Navigator.of(context).push(
      AstuteRoute(
        builder: (_) => DeckViewerScreen(
          app: widget.app,
          deck: shelf,
          title: context.l10n.cameBack,
          initialIndex: shelf.indexOf(pill),
          answering: true,
          source: 'came back',
        ),
      ),
    );
  }

  /// A side leant to on the Pick a side shelf: the card's answer, the side
  /// as the card's own buttons record it and how sure as the card asks it
  /// of a question with a right answer, and the card counted as read, like
  /// any answer given on a shelf.
  Future<void> _lean(Pill pill, int side, int confidence) async {
    Analytics.capture('explore leaned', {
      'pill_id': pill.id,
      'side': side,
      'confidence': confidence,
    });
    await widget.app.recordAnswer(pill.id, '$side', confidence: confidence);
    await widget.app.markReadElsewhere(pill.id);
  }

  Widget _found(BuildContext context) {
    final String asked = _query.trim();
    if (asked.isEmpty) {
      if (_kind case final CardKind kind) return _ofKind(context, kind);
      // Before anything is typed: words to try, the areas by need, and
      // the cards by kind (prototype A7).
      return _start(context);
    }
    // The page of Explore it is the name of; then the paths' answers, a way
    // through what was asked for before the cards that mention it; then the
    // page that is only near it, and the books.
    final List<PathFound> paths = pathsFound(asked, widget.app, context.l10n);
    final List<ExplorePage> pages = _pagesFor(asked);
    final List<ExplorePage> named = _pagesFor(asked, itself: true);
    final List<Pill> rows = _cardsFor(asked, paths);
    final List<CardBook> books = _booksFor(asked);
    final List<Widget> firsts = [
      for (final ExplorePage page in named) ...[
        _pageFound(context, page),
        ..._held(context, page, asked),
      ],
      for (final PathFound found in paths)
        PathFoundRow(app: widget.app, found: found),
      for (final ExplorePage page in pages)
        if (!named.contains(page)) _pageFound(context, page),
      if (named.isEmpty)
        for (final CardBook book in books) _bookFound(context, book),
    ];
    if (rows.isEmpty && firsts.isEmpty) {
      return _start(context, nothing: context.l10n.nothingForYet(asked));
    }
    final int over = firsts.length, head = over + 1;
    return ListView.builder(
      key: const ValueKey('search-found'),
      padding: margins(context, const EdgeInsets.fromLTRB(20, 4, 20, 120)),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: head + rows.length,
      itemBuilder: (context, i) {
        if (i < over) return firsts[i];
        if (i == over) {
          if (rows.isEmpty) return const SizedBox.shrink();
          return Pad(
            padding: const EdgeInsets.only(top: 4, bottom: 10),
            child: Text(
              context.l10n.kindCards(rows.length),
              style: AppText.body(size: 13, color: context.p.inkMuted),
            ),
          );
        }
        final Pill pill = rows[i - head];
        return Pad(
          padding: const EdgeInsets.only(bottom: 7),
          child: CardRow(pill: pill, onTap: () => _open(rows, pill)),
        );
      },
    );
  }

  /// The cards a search lists under what it found on the paths ([paths]):
  /// those that hold the words [asked], then the ones of those paths.
  ///
  /// The cards are in English. In another language, where a path or a page
  /// answered the reader's own word, a card holds that word by chance unless
  /// it is the very same: "soldi" is money, and no soldier.
  List<Pill> _cardsFor(String asked, List<PathFound> paths) {
    final bool whole =
        Localizations.localeOf(context).languageCode != 'en' &&
        (paths.isNotEmpty || _pagesFor(asked).isNotEmpty);
    List<Pill> found({Iterable<Pill>? from}) =>
        searchPills(asked, home: widget.app.place, from: from, whole: whole);
    final Set<String> had = {};
    return [
      ...found(),
      // What the server found besides, its bank being the newest: added to
      // the phone's and never in its place, so an answer of nothing empties
      // no list. Less a card about a place this reader no longer lives in:
      // the server knows the place their backup holds, and the phone the
      // one they have now.
      if (_serverHitsFor == asked) ...found(from: _serverHits ?? const []),
      for (final PathFound f in paths) ...f.cards,
    ].where((p) => had.add(p.id)).toList();
  }

  /// The pages of Explore that [asked] names ("books", for Books & courses);
  /// with [itself], only those it says nothing more than.
  List<ExplorePage> _pagesFor(String asked, {bool itself = false}) => [
    for (final ExplorePage page in _pages)
      if (asksFor(
        asked,
        [
          page.title(language) ?? context.l10n.booksAndCourses,
          ?page.title('en'),
          ...page.find(language),
        ],
        context.l10n,
        itself: itself,
      ))
        page,
  ];

  /// A [page] among the answers, as its chip looks when it is lit: the
  /// search closes and Explore turns to it.
  Widget _pageFound(BuildContext context, ExplorePage page) {
    final Palette p = context.p;
    return FoundRow(
      key: ValueKey('search-page-${page.id}'),
      picture: FoundRow.tile(
        colour: p.inverse,
        mark: ProfileMark(_markOf(page), size: 24, color: p.onInverse),
      ),
      title: page.title(language) ?? context.l10n.booksAndCourses,
      line: page.line(language) ?? '',
      onTap: () {
        _closeSearch();
        if (page.id != _page) _turnTo(page.id);
        // The shelves are laid out again once the search has gone.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _list.hasClients) _list.jumpTo(0);
        });
      },
    );
  }

  /// What the [page] that was [asked] for by its name holds, one by one:
  /// for "courses" every course, for "books" every book, those of the
  /// reader's own areas first, and for the page's own name both.
  List<Widget> _held(BuildContext context, ExplorePage page, String asked) {
    final AppLocalizations l = context.l10n;
    bool says(String word) => asksFor(asked, [word], l, itself: true);
    bool holds(String block) => page.sections.any((s) => s.block == block);
    final bool courses = says(l.learnCoursesTitle) || says('courses');
    final bool books = says(l.learnBooksTitle) || says('books');
    return [
      if (holds('learn') && (courses || !books))
        for (final PathFound course in coursesFound())
          PathFoundRow(app: widget.app, found: course),
      if (holds('library') && (books || !courses))
        for (final CardBook book in favouring(
          booksOf(PillBank.live, today: widget.app.today),
          widget.app.aims,
        ))
          _bookFound(context, book),
    ].take(kSearchHeld.value).toList();
  }

  Widget _bookFound(BuildContext context, CardBook book) => FoundRow(
    key: ValueKey('search-book-${book.id}'),
    picture: BookCover(
      book: book,
      width: FoundRow.wide,
      listenMark: BookCover.canListen(widget.app, book),
    ),
    title: book.book.title,
    line: book.book.author,
    onTap: () => openBookPage(context, widget.app, book, from: 'search'),
  );

  /// The search put away, nothing typed in it.
  void _closeSearch() {
    _field.clear();
    _focus.unfocus();
    setState(() {
      _searching = false;
      _query = '';
      _kind = null;
    });
  }

  /// The books whose title or author holds every word [asked], three at most.
  List<CardBook> _booksFor(String asked) {
    final List<String> words = asked.toLowerCase().split(RegExp(r'\s+'));
    if (asked.length < 3) return const [];
    return [
      for (final CardBook b in booksOf(PillBank.live, today: widget.app.today))
        if (words.every(
          '${b.book.title} ${b.book.author}'.toLowerCase().contains,
        ))
          b,
    ].take(kSearchBooks.value).toList();
  }

  /// Before anything is typed, or when nothing was found ([nothing]): words
  /// to try, the skills, and the cards by kind.
  Widget _start(BuildContext context, {String? nothing}) {
    return SearchStart(
      nothing: nothing,
      skills: SearchStart.kSkills.on(widget.app.remoteHere)
          ? <Skill>{...pickedSkills(widget.app), ...Skill.values}.toList()
          : const [],
      onSkill: (skill) =>
          SkillScreen.open(context, widget.app, skill, from: 'search'),
      day: widget.app.today,
      onTry: (word) {
        Analytics.capture('explore search tried', {'word': word});
        _field.value = TextEditingValue(
          text: word,
          selection: TextSelection.collapsed(offset: word.length),
        );
        _typed(word);
      },
      onArea: (area) =>
          AreaScreen.open(context, widget.app, area, from: 'search'),
      onKind: (kind) {
        Analytics.capture('explore search kind', {'kind': kind.name});
        _focus.unfocus();
        setState(() => _kind = kind);
      },
    );
  }

  /// The cards of [kind], under the empty search field: unread first, with
  /// the kind's name, how many, and the way back to the start.
  Widget _ofKind(BuildContext context, CardKind kind) {
    final l = context.l10n;
    final Palette p = context.p;
    final List<Pill> rows = cardsOfKind(
      kind,
      day: widget.app.today,
      home: widget.app.place,
      read: widget.app.seenIds,
    );
    return ListView(
      key: ValueKey('search-kind-list-${kind.name}'),
      padding: margins(context, const EdgeInsets.fromLTRB(20, 2, 20, 120)),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                kindName(l, kind),
                style: AppText.display(
                  size: 22,
                  weight: FontWeight.w600,
                  spacing: -0.5,
                  color: p.ink,
                ),
              ),
            ),
            IconButton(
              key: const ValueKey('search-kind-clear'),
              tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
              onPressed: () => setState(() => _kind = null),
              icon: Icon(Icons.close_rounded, color: p.inkMuted),
            ),
          ],
        ),
        Pad(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            l.kindCards(rows.length),
            style: AppText.body(size: 12, color: p.ink.withValues(alpha: 0.42)),
          ),
        ),
        for (final Pill pill in rows)
          Pad(
            padding: const EdgeInsets.only(bottom: 7),
            child: CardRow(
              pill: pill,
              read: widget.app.seenIds.contains(pill.id),
              onTap: () => _open(rows, pill),
            ),
          ),
      ],
    );
  }

  /// A true story, played full screen out of the tile it was opened from.
  /// Opening it is reading the card, as opening a card from any shelf is,
  /// and its last screen opens the card itself, in the story's place.
  void _playStory(List<Pill> shelf, Pill pill, Rect? from) {
    _sight.opened();
    final AppState app = widget.app;
    final String title = _subject ?? context.l10n.tabExplore;
    app.markReadElsewhere(pill.id);
    Navigator.of(context).push(
      StoryRoute(
        builder: (context) => ListenableBuilder(
          listenable: app,
          builder: (context, _) => StoryPlayer(
            pill: pill,
            from: from,
            rank: shelf.indexOf(pill) + 1,
            facts: app.cardFacts(pill.id),
            saved: app.isSaved(pill.id),
            onSave: () => app.toggleSaved(pill.id),
            onShare: () => showShareSheet(context, pill),
            onOpenCard: () => Navigator.of(context).pushReplacement(
              AstuteRoute<void>(
                builder: (_) => DeckViewerScreen(
                  app: app,
                  deck: [pill],
                  title: title,
                  countsAsRead: true,
                  source: 'story',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// A video card, played on the whole screen: out of its tile where the
  /// tile is one a film grows from ([from], videoHeroTag), as it always
  /// was. Watching it is reading the card, as opening a card from any shelf
  /// is: its tile is ticked, and the feed deals it no more.
  void _playFilm(VideoCard film, Pill pill, {Object? from}) {
    _sight.opened();
    widget.app.markReadElsewhere(pill.id);
    openVideoCard(context, film, language: language, heroTag: from);
  }

  /// [title] is the shelf's own name where it has one, said over the cards
  /// so the reader knows which shelf they are in (owner, 20 December 2026:
  /// every shelf opened under "Explore").
  void _open(List<Pill> shelf, Pill pill, {String? title}) {
    final VideoCard? film = videoCardOf(pill);
    if (film != null) {
      _playFilm(film, pill);
      return;
    }
    // Opened from the shelf a finger was last on, which the shelf counts.
    _sight.opened();
    noteOpened(widget.app, pill, 'explore');
    // A film among the cards is played from its tile, never swiped to as
    // a card with nothing on it.
    final List<Pill> cards = [
      for (final Pill p in shelf)
        if (videoCardOf(p) == null) p,
    ];
    openDeckViewer(
      context,
      widget.app,
      cards,
      title ?? ShelfFrame.touched ?? _subject ?? context.l10n.tabExplore,
      initialIndex: cards.indexOf(pill),
      // Nothing here was dealt: a card read here is read.
      countsAsRead: true,
      source: 'explore',
      // And it never runs out: after the row, more like it, then wider.
      more: _endless(cards).next,
    );
  }

  /// [sections] with the day's own rows (lib/explore/daily_rows.dart),
  /// where the document asks for them (`"daily": true`, as
  /// remote/explore.json does). A document that does not ask, and the
  /// build's own Explore, are drawn as they are.
  ///
  /// Only what reaches this reader counts (its audience, a block this build
  /// draws); with `"dailyThemes": true` the document's themed rows give way
  /// to the day's turn of them; and the shelves of what the reader wants to
  /// learn come in among them (learnForSections).
  /// The special theme of the day, as [_withDay] last found it.
  ExploreEvent? _event;

  List<ExploreSection> _withDay(List<ExploreSection> sections) {
    final Map<String, Object?> part = Remote.config.part('explore');
    final RemoteContext who = widget.app.remoteContext(language);
    // A special theme on its days (`events`): its banner and sections on
    // the page, its themes over the document's, its tint at the top.
    final ExploreEvent? event = ExploreEvent.of(part, who);
    _event = event;
    return dayPage(
      sections,
      part,
      widget.app.today,
      event: event,
      goalPicked: widget.app.aims.isNotEmpty,
      shown: (s) =>
          kExploreBlocks.containsKey(s.block) &&
          !isReplaced(s, subjectPage: _subject != null) &&
          Audience.allows(s.audience, who, salt: s.id),
      personal: learnForSections(widget.app),
    );
  }

  /// The dealer after a row opened from Explore: the cards it has not
  /// shown, chosen for the reader one by one ([kFlowForYou]), or nearest the
  /// row first; unread before read, read longest ago before read lately.
  EndlessDeal _endless(List<Pill> row) {
    final AppState app = widget.app;
    final Map<String, int> lastRead = {};
    for (final MapEntry<String, List<String>> day in app.readDays.entries) {
      final DateTime? date = DateTime.tryParse(day.key);
      if (date == null) continue;
      final int n = dayNumber(date);
      for (final String id in day.value) {
        if ((lastRead[id] ?? -1 << 30) < n) lastRead[id] = n;
      }
    }
    return EndlessDeal(
      shelf: row,
      done: (p) => app.seenIds.contains(p.id) || app.answerFor(p.id) != null,
      lastSeen: (p) => lastRead[p.id],
      day: app.today,
      reader: kFlowForYou.on(app.remoteHere) ? () => shelves.flowReader : null,
      within: _subject,
    );
  }
}

/// The mark of a [page] of Explore, on its chip and where a search finds it.
String _markOf(ExplorePage page) =>
    page.icon == 'course' ? ProfileMarks.course : ProfileMarks.book;

/// The search, open: the field over every card, and the way out of it.
class _Head extends StatelessWidget {
  const _Head({
    required this.field,
    required this.focus,
    required this.onCloseSearch,
    required this.onChanged,
  });

  final TextEditingController field;
  final FocusNode focus;
  final VoidCallback onCloseSearch;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Container(
            height: 38,
            padding: margins(
              context,
              const EdgeInsets.symmetric(horizontal: 13),
            ),
            decoration: BoxDecoration(
              color: context.p.ink.withValues(alpha: 0.07),
              borderRadius: rounded(19),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search_rounded,
                  size: 16,
                  color: context.p.ink.withValues(alpha: 0.6),
                ),
                const Gap.across(9),
                Expanded(
                  child: TextField(
                    controller: field,
                    focusNode: focus,
                    onChanged: onChanged,
                    textInputAction: TextInputAction.search,
                    style: AppText.body(size: 14.5, color: context.p.ink),
                    cursorColor: context.p.ink,
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      hintText: context.l10n.searchEveryCard,
                      hintStyle: AppText.body(
                        size: 14.5,
                        color: context.p.inkFaint,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onCloseSearch,
          child: Pad(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              context.l10n.cancel,
              style: AppText.body(
                size: 14,
                weight: FontWeight.w500,
                color: context.p.inkMuted,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// How tall the row of the lens and the subjects is.
const double _headRow = 50;

/// The ways straight to every course and every book, between All and the
/// subjects, each opening the page its shelf's See all does. None since Books
/// & courses is a page of Explore itself (`explore.pages`, owner, 28 December
/// 2026: "a page of Explore, not one that opens"); the server can put them
/// back.
const RemoteNames kExploreDoors = RemoteNames(
  'explore.doors',
  fallback: [],
  of: ['books', 'courses'],
);

/// Every subject, across the top, narrowing every shelf at once, after the
/// lens, All, the pages of Explore's own ([ExplorePage]) and the doors
/// ([kExploreDoors]). The chip that is lit is always in sight, whoever lit
/// it: one opened from a shelf further down comes to the middle of the row.
///
/// The mark keeps the subject's colour even when the chip is not chosen,
/// which is what makes the row readable as a palette rather than as a row
/// of grey pills.
class _SubjectRow extends StatefulWidget {
  const _SubjectRow({
    required this.selected,
    required this.page,
    required this.pages,
    required this.language,
    required this.onPick,
    required this.onPage,
    required this.onSearch,
    required this.onDoor,
  });

  final String? selected;

  /// The page in view, by its id, or null.
  final String? page;
  final List<ExplorePage> pages;
  final String language;

  /// One of [pages], tapped.
  final ValueChanged<String> onPage;

  /// One of [kExploreDoors], tapped.
  final ValueChanged<String> onDoor;

  /// The lens at the head of the row: the search over every card.
  final VoidCallback onSearch;

  /// Null clears the filter — the "All" at the head of the row.
  final ValueChanged<String?> onPick;

  /// The row's subjects: Thinking first, then the mix's. Thinking is no
  /// subject of the mix, which can never turn it off, but more than half
  /// the deck is its cards, and a reader looking for them has a chip for
  /// them like any subject's. Its card is white, so its chip is lit in the
  /// page's inverse and its mark is drawn in the ink.
  static const List<MixSubject> subjects = [
    MixSubject('thinking', 'Thinking', kThinkingWhite),
    ...kMixSubjects,
  ];

  @override
  State<_SubjectRow> createState() => _SubjectRowState();
}

class _SubjectRowState extends State<_SubjectRow> {
  final GlobalKey _lit = GlobalKey();

  @override
  void didUpdateWidget(_SubjectRow old) {
    super.didUpdateWidget(old);
    if (old.selected == widget.selected && old.page == widget.page) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final BuildContext? chip = _lit.currentContext;
      if (!mounted || chip == null) return;
      Scrollable.ensureVisible(
        chip,
        alignment: 0.5,
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final l = context.l10n;
    final bool all = widget.selected == null && widget.page == null;
    final List<Widget> chips = [
      _Lens(onTap: widget.onSearch),
      // "All" first, so the way back to everything is a chip and not the
      // knowledge that tapping the lit one again clears it.
      _Chip(
        // The key says which subject and whether it is chosen, so the one
        // thing this row does can be seen from outside it.
        key: ValueKey('subject-${l.all}-${all ? 'on' : 'off'}'),
        lit: all ? _lit : null,
        label: l.all,
        on: all,
        colour: p.inverse,
        ink: p.onInverse,
        onTap: () => widget.onPick(null),
      ),
      for (final ExplorePage page in widget.pages)
        _Chip(
          key: ValueKey(
            'page-${page.id}-${page.id == widget.page ? 'on' : 'off'}',
          ),
          lit: page.id == widget.page ? _lit : null,
          label: page.title(widget.language) ?? l.booksAndCourses,
          on: page.id == widget.page,
          colour: p.inverse,
          ink: p.onInverse,
          mark: (ink) => ProfileMark(_markOf(page), size: 15, color: ink),
          onTap: () => widget.onPage(page.id),
        ),
      for (final String door in kExploreDoors.value)
        _Chip(
          key: ValueKey('explore-door-$door'),
          label: door == 'books' ? l.learnBooksTitle : l.learnCoursesTitle,
          mark: (ink) => ProfileMark(
            door == 'books' ? ProfileMarks.book : ProfileMarks.course,
            size: 15,
            color: ink,
          ),
          onTap: () => widget.onDoor(door),
        ),
      for (final MixSubject subject in _SubjectRow.subjects)
        _subject(context, subject),
    ];
    return SizedBox(
      height: _headRow,
      child: SingleChildScrollView(
        key: const ValueKey('explore-chips'),
        scrollDirection: Axis.horizontal,
        padding: margins(context, const EdgeInsets.symmetric(horizontal: 20)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (int i, Widget chip) in chips.indexed) ...[
              if (i > 0) const Gap.across(7),
              chip,
            ],
          ],
        ),
      ),
    );
  }

  Widget _subject(BuildContext context, MixSubject subject) {
    final p = context.p;
    final bool on = widget.selected == subject.name;
    // Thinking's white would vanish on paper: lit, it takes the page's
    // inverse, and its mark the ink.
    final bool white = subject.key == 'thinking';
    final Color colour = white ? p.inverse : subject.color;
    return _Chip(
      key: ValueKey('subject-${subject.name}-${on ? 'on' : 'off'}'),
      lit: on ? _lit : null,
      // In the reader's language: the name is the key, never the label.
      label: context.l10n.subjectOf(subject.name),
      on: on,
      colour: colour,
      ink: inkOn(colour),
      mark: (ink) => SubjectIcon(
        subject: subject.name,
        size: 14,
        ink: on ? ink : (white ? p.ink : legibleOn(subject.color, p.surface)),
      ),
      onTap: () => widget.onPick(subject.name),
    );
  }
}

/// One chip of the row: its mark, its name, and its colour once it is lit.
class _Chip extends StatelessWidget {
  const _Chip({
    super.key,
    required this.label,
    required this.onTap,
    this.lit,
    this.on = false,
    this.colour,
    this.ink,
    this.mark,
  });

  final String label;
  final VoidCallback onTap;

  /// What the row finds the lit chip by.
  final GlobalKey? lit;
  final bool on;

  /// Its ground and its ink once it is lit.
  final Color? colour;
  final Color? ink;

  /// Its mark, drawn in the ink it is handed.
  final Widget Function(Color ink)? mark;

  @override
  Widget build(BuildContext context) {
    final p = context.p;
    final Color said = on ? ink! : p.ink;
    return Semantics(
      key: lit,
      button: true,
      selected: on,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: _headRow,
          child: Align(
            alignment: Alignment.topCenter,
            widthFactor: 1,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              height: 36,
              constraints: const BoxConstraints(minWidth: 44),
              padding: margins(
                context,
                const EdgeInsets.symmetric(horizontal: 13),
              ),
              decoration: BoxDecoration(
                color: on ? colour : p.ink.withValues(alpha: 0.06),
                borderRadius: rounded(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (mark case final Widget Function(Color) draw) ...[
                    draw(said),
                    const Gap.across(8),
                  ],
                  Text(
                    label,
                    style: AppText.body(
                      size: 12.5,
                      weight: FontWeight.w600,
                      color: on ? said : p.ink.withValues(alpha: 0.62),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The lens at the head of the subjects' row: the search over every card,
/// drawn as a chip of the row, the same height, corners and ground, and set
/// at the top of the row as the chips are, so the row reads as one line.
class _Lens extends StatelessWidget {
  const _Lens({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      key: const ValueKey('explore-search'),
      button: true,
      label: context.l10n.searchEveryCard,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Align(
          alignment: Alignment.topCenter,
          child: Container(
            width: 44,
            height: 36,
            decoration: BoxDecoration(
              color: context.p.ink.withValues(alpha: 0.06),
              borderRadius: rounded(12),
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.search_rounded,
              size: 18,
              color: context.p.ink.withValues(alpha: 0.7),
            ),
          ),
        ),
      ),
    );
  }
}
