import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/data/card_page_store_base.dart';
import 'package:astuto/data/card_pages.dart';
import 'package:astuto/data/topics.dart';
import 'package:astuto/l10n/app_localizations.dart';
import 'package:astuto/measure/card_read.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/widgets/pill_card.dart';
import 'package:astuto/widgets/pill_card_stack.dart';
import 'package:astuto/widgets/web/card_kit.dart';
import 'package:astuto/widgets/web/fake_web_surface.dart';
import 'package:astuto/widgets/web/page_gestures.dart';
import 'package:astuto/widgets/web/page_messages.dart';
import 'package:astuto/widgets/web/page_turn.dart';
import 'package:astuto/widgets/web/web_card_face.dart';
import 'package:astuto/widgets/web/web_card_page.dart';
import 'package:astuto/widgets/web/web_surface.dart';

/// The kit, put together at once: what the page carries is card_kit_test's
/// to check; here it is enough that the page was asked for with its env.
class _InstantKit extends CardKit {
  final List<PageEnv> asked = [];

  @override
  Future<String> page(String html, PageEnv env) {
    asked.add(env);
    return Future.value('<assembled>$html');
  }
}

/// A card that names its page, as the bank sends it, rather than carrying it.
Pill _named(String id) {
  final Pill p = _card(id);
  return Pill(
    id: p.id,
    topic: p.topic,
    color: p.color,
    ink: p.ink,
    tint: p.tint,
    question: p.question,
    answer: p.answer,
    barMove: p.barMove,
    source: p.source,
    challenge: p.challenge,
    web: WebFace(page: 'pages/$id.html', label: p.web!.label),
  );
}

Pill _card(
  String id, {
  Challenge challenge = const PageJudged(),
  WebTouch touch = WebTouch.taps,
}) {
  final TopicStyle style = kTopics['medicine']!;
  return Pill(
    id: id,
    topic: style.name,
    color: style.color,
    ink: style.ink,
    tint: style.tint,
    question: 'Which group of children caught the most polio in 1954?',
    answer: 'The children given salt water.',
    barMove: 'Who picks a treatment can matter as much as the treatment.',
    source: 'Francis et al., 1955',
    challenge: challenge,
    web: WebFace(
      html: '<article class="card" id="card"></article><script>Kit.single()</script>',
      touch: touch,
      label: 'A table with three groups of children and ten chips to stake.',
    ),
  );
}

class _Deck extends StatefulWidget {
  const _Deck({
    required this.deck,
    required this.answers,
    required this.stints,
    this.answering = true,
    this.likes = false,
  });

  final List<Pill> deck;
  final List<(String, String, int?)> answers;
  final List<CardStint> stints;
  final bool answering;

  /// Whether the deck's cards can be liked, as the app's are: a hold on the
  /// card on top.
  final bool likes;

  @override
  State<_Deck> createState() => _DeckState();
}

class _DeckState extends State<_Deck> {
  int index = 0;
  final Map<String, Answer> given = {};

  @override
  Widget build(BuildContext context) => MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: PillCardStack(
        deck: widget.deck,
        index: index,
        answering: widget.answering,
        onAdvance: () => setState(() => index++),
        reviewIds: const {},
        answerFor: (id) => given[id],
        onAnswer: (id, response, confidence, reason) {
          widget.answers.add((id, response, confidence));
          given[id] = Answer(response, confidence: confidence);
        },
        onRead: widget.stints.add,
        isSaved: (_) => false,
        onSave: (_) {},
        onShare: (_) {},
        isLiked: widget.likes ? (_) => false : null,
        onLike: widget.likes ? (_) {} : null,
      ),
    ),
  );
}

Finder _back() => find.byWidgetPredicate((w) => w is PillCard && w.flipped);

/// How visible the deck is: out of sight while its card in front waits
/// for its page, or not.
double _cardOpacity(WidgetTester tester) => tester
    .widget<AnimatedOpacity>(
      find
          .descendant(
            of: find.byType(PageHold),
            matching: find.byType(AnimatedOpacity),
          )
          .first,
    )
    .opacity;

/// How visible a card's page is inside its card, as it is on screen this
/// frame, not where its fade is headed: the card in front by default, the
/// one under it at [depth] 1. The deck lays the card furthest back first.
double _pageOpacity(WidgetTester tester, {int depth = 0}) {
  final List<Element> pages = find
      .byKey(const ValueKey('fake-page'))
      .evaluate()
      .toList();
  return tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.byWidget(pages[pages.length - 1 - depth].widget),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;
}

void main() {
  late _InstantKit kit;
  bool readyOnLoad = true;

  setUp(() {
    kit = _InstantKit();
    CardKit.instance = kit;
    readyOnLoad = true;
    FakeWebSurface.reset();
    WebSurfaces.live = 0;
    WebSurfaces.debugUse(() => FakeWebSurface(readyOnLoad: readyOnLoad));
  });

  tearDown(() {
    CardKit.instance = CardKit();
    WebSurfaces.debugUse(null);
    WebSurfaces.watching = null;
  });

  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('a page that answers turns its card over: the card narrows to '
      'its edge, the page is told to change face there, and it opens again', (
    tester,
  ) async {
    await tester.pumpWidget(_Deck(deck: [_card('a')], answers: [], stints: []));
    await settle(tester);
    expect(kit.asked.single.turns, isTrue);
    final FakeWebSurface page = FakeWebSurface.made.single;
    Iterable<Object?> halves() => page.told.where((m) => m['t'] == 'half');
    double width() => tester
        .widget<Transform>(
          find
              .descendant(
                of: find.byType(TurningCard),
                matching: find.byType(Transform),
              )
              .first,
        )
        .transform
        .storage[0];

    page.say(const PageTurn());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    expect(width(), lessThan(.95));
    expect(halves(), isEmpty);
    await tester.pump(const Duration(milliseconds: 40));
    expect(halves(), hasLength(1));
    expect(width(), lessThan(.05));
    await settle(tester);
    expect(width(), 1);

    // And again at a tap, which the page asks for in the same way.
    page.say(const PageTurn());
    await settle(tester);
    expect(halves(), hasLength(2));
    expect(width(), 1);
  });

  testWidgets('a card is held out of sight until its page has drawn, then '
      'comes in whole', (tester) async {
    readyOnLoad = false;
    await tester.pumpWidget(_Deck(deck: [_card('a')], answers: [], stints: []));
    await settle(tester);

    // Out of sight, but drawn: the page inside it comes up at full strength.
    final FakeWebSurface page = FakeWebSurface.made.single;
    expect(page.html, startsWith('<assembled>'));
    expect(_cardOpacity(tester), kWaitingOpacity);
    expect(_pageOpacity(tester), 1);

    page.say(const PageReady());
    await settle(tester);
    expect(_cardOpacity(tester), 1);
    expect(_pageOpacity(tester), 1);
  });

  testWidgets('a page slow to draw: past the hold the card stands on its '
      'poster, and the page comes over it when it draws', (tester) async {
    readyOnLoad = false;
    await tester.pumpWidget(_Deck(deck: [_card('a')], answers: [], stints: []));
    await settle(tester);
    await tester.pump(WebCardPage.hold);
    await settle(tester);

    // The question, drawn natively, under a page not yet shown.
    expect(_cardOpacity(tester), 1);
    expect(find.text(_card('a').question), findsWidgets);
    expect(_pageOpacity(tester), kWaitingOpacity);

    FakeWebSurface.made.single.say(const PageReady());
    await settle(tester);
    expect(_pageOpacity(tester), 1);
  });

  testWidgets('the cards behind wait with the card in front; one that rises '
      'to the front before its page drew stays in sight, on its poster', (
    tester,
  ) async {
    readyOnLoad = false;
    await tester.pumpWidget(
      _Deck(deck: [_card('a'), _card('b')], answers: [], stints: []),
    );
    await settle(tester);

    // Nothing stands in the place of the card in front while it waits.
    expect(_cardOpacity(tester), kWaitingOpacity);
    FakeWebSurface.made.first.say(const PageReady());
    await settle(tester);
    expect(_cardOpacity(tester), 1);
    expect(_pageOpacity(tester, depth: 1), kWaitingOpacity);

    // Up in front before its page drew, it stays in sight.
    FakeWebSurface.made.first.say(const PageDone());
    await settle(tester);
    await settle(tester);
    expect(_cardOpacity(tester), 1);
    expect(_pageOpacity(tester), kWaitingOpacity);
    FakeWebSurface.made[1].say(const PageReady());
    await settle(tester);
    expect(_pageOpacity(tester), 1);
  });

  testWidgets('a card that rises to the front keeps the page it drew '
      'underneath, on a deck whose cards can be liked', (tester) async {
    await tester.pumpWidget(
      _Deck(
        deck: [_card('a'), _card('b')],
        answers: [],
        stints: [],
        likes: true,
      ),
    );
    await settle(tester);
    // The furthest back first: the page under the card on top.
    final Element under = find
        .byKey(const ValueKey('fake-page'))
        .evaluate()
        .first;

    FakeWebSurface.made.first.say(const PageDone());
    await settle(tester);
    await settle(tester);

    // The same page, not one built again from nothing as the card rose: a
    // page built again is a drawing gone for a frame, which on a phone is a
    // flash of the card without it.
    expect(find.byKey(const ValueKey('fake-page')).evaluate(), contains(under));
    expect(_pageOpacity(tester), 1);
  });

  testWidgets('the card under the top one shows its page as soon as it has '
      'drawn, so it comes up whole', (tester) async {
    readyOnLoad = false;
    await tester.pumpWidget(
      _Deck(deck: [_card('a'), _card('b')], answers: [], stints: []),
    );
    await settle(tester);
    FakeWebSurface.made.first.say(const PageReady());
    await settle(tester);
    expect(_pageOpacity(tester, depth: 1), kWaitingOpacity);

    // Drawn underneath, where the deck keeps the clock stopped: the page is
    // on the card at once, not left on the first frame of a fade.
    FakeWebSurface.made[1].say(const PageReady());
    await settle(tester);
    expect(_pageOpacity(tester, depth: 1), 1);
  });

  testWidgets('a card dealt to the front before its page drew waits for it '
      'out of sight, as a card met cold does', (tester) async {
    readyOnLoad = false;
    final Pill a = _card('a'), b = _card('b');
    await tester.pumpWidget(_Deck(deck: [a, b], answers: [], stints: []));
    await settle(tester);
    FakeWebSurface.made.first.say(const PageReady());
    await settle(tester);
    expect(_cardOpacity(tester), 1);

    // A new deal puts b in front, its page not drawn yet.
    await tester.pumpWidget(_Deck(deck: [b, a], answers: [], stints: []));
    await settle(tester);
    expect(_cardOpacity(tester), kWaitingOpacity);
    FakeWebSurface.made[1].say(const PageReady());
    await settle(tester);
    expect(_cardOpacity(tester), 1);
  });

  testWidgets('a card thrown from its page and let go where the page cannot '
      'hear it, over the card under it or over the app, still ends its throw: '
      'carried far it goes, a little it comes home', (tester) async {
    await tester.pumpWidget(
      _Deck(
        deck: [
          _card('a', challenge: const NoChallenge()),
          _card('b'),
          _card('c'),
        ],
        answers: [],
        stints: [],
      ),
    );
    await settle(tester);
    final FakeWebSurface a = FakeWebSurface.made.first;
    int index() => tester.state<_DeckState>(find.byType(_Deck)).index;
    // The page hands the drag out (web build); the button comes up where
    // only the app's window hears it.
    Future<void> carryAndLetGo(double dx) async {
      a.say(const PagePan('start'));
      for (int i = 0; i < 10; i++) {
        a.say(PagePan('update', delta: Offset(dx / 10, 0)));
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(WebSurfaces.watching, isNotNull);
      WebSurfaces.watching!();
      await settle(tester);
      await settle(tester);
      expect(WebSurfaces.watching, isNull);
    }

    await carryAndLetGo(-40);
    expect(index(), 0);
    await carryAndLetGo(-260);
    expect(index(), 1);
    // The card under it is in front now, and its page is told so.
    expect(FakeWebSurface.made[1].told.last, {'t': 'show'});
  });

  testWidgets('on the web build a page lets the pointer through whenever '
      'something is drawn over it: a sheet risen over its card, and the card '
      'in front of it', (tester) async {
    // A card of words in front, a drawn card under it: the taps on the card
    // in front are its own, not the page's under it.
    final TopicStyle style = kTopics['nature']!;
    final Pill words = Pill(
      id: 'w',
      topic: style.name,
      color: style.color,
      ink: style.ink,
      tint: style.tint,
      question: 'Why does a straw stop working at ten metres?',
      answer: 'The air pushes the drink up, and it can push only so far.',
      barMove: 'Nobody sucks a drink up a straw.',
      source: 'Veritasium, 2012',
    );
    await tester.pumpWidget(
      _Deck(deck: [words, _card('b')], answers: [], stints: []),
    );
    await settle(tester);
    final FakeWebSurface under = FakeWebSurface.made.single;
    expect(under.touchable, isFalse);

    // Thrown, the drawn card is in front and its page takes the finger.
    final Offset centre = tester.getCenter(find.byType(PillCardStack));
    await tester.dragFrom(centre, const Offset(-300, 0));
    await settle(tester);
    await settle(tester);
    expect(tester.state<_DeckState>(find.byType(_Deck)).index, 1);
    expect(under.touchable, isTrue);

    // A sheet rises over the card, as Go deeper and Why this card do: the
    // page lets the pointer through to the sheet until it goes.
    final BuildContext context = tester.element(find.byType(PillCardStack));
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => const SizedBox(height: 300, child: Text('Go deeper')),
    );
    await settle(tester);
    expect(find.text('Go deeper'), findsOneWidget);
    expect(under.touchable, isFalse);
    Navigator.of(context).pop();
    await settle(tester);
    await settle(tester);
    expect(under.touchable, isTrue);
  });

  testWidgets('the fourth drawn card of a day, risen after three thrown, '
      'is told it is in front and takes the finger at once: its answers '
      'never wait on a tap elsewhere', (tester) async {
    await tester.pumpWidget(
      _Deck(
        deck: [
          _card('a', challenge: const NoChallenge()),
          _card('b', challenge: const NoChallenge()),
          _card('c', challenge: const NoChallenge()),
          _card('d'),
        ],
        answers: [],
        stints: [],
      ),
    );
    await settle(tester);
    int index() => tester.state<_DeckState>(find.byType(_Deck)).index;
    final Offset centre = tester.getCenter(find.byType(PillCardStack));
    for (int thrown = 1; thrown <= 3; thrown++) {
      await tester.dragFrom(centre, const Offset(-300, 0));
      await settle(tester);
      await settle(tester);
      expect(index(), thrown);
    }
    final FakeWebSurface d = FakeWebSurface.made.singleWhere(
      (s) =>
          !s.disposed && (s.html ?? '').contains('<assembled>') && s.touchable,
    );
    expect(d.told.last, {'t': 'show'});
    expect(d.gestures.map((f) => f.type), contains(TapGestureRecognizer));
  });

  testWidgets('a page in a place that keeps it from the finger lets the '
      'pointer through, and one inside another is shut if either is', (
    tester,
  ) async {
    final FakeWebSurface page = FakeWebSurface();
    Widget at(bool outer, bool inner) => MaterialApp(
      home: PageTouch(
        open: outer,
        child: PageTouch(
          open: inner,
          child: page.view(gestures: const {}),
        ),
      ),
    );
    await tester.pumpWidget(at(true, true));
    expect(page.touchable, isTrue);
    await tester.pumpWidget(at(false, true));
    expect(page.touchable, isFalse);
    await tester.pumpWidget(at(true, false));
    expect(page.touchable, isFalse);
    await tester.pumpWidget(at(true, true));
    expect(page.touchable, isTrue);
  });

  testWidgets('a card met with its page drawn is never held', (tester) async {
    await tester.pumpWidget(_Deck(deck: [_card('a')], answers: [], stints: []));
    await settle(tester);
    expect(_cardOpacity(tester), 1);
    expect(_pageOpacity(tester), 1);
  });

  testWidgets('the page is told where it is, and when it is in front of the '
      'reader', (tester) async {
    await tester.pumpWidget(_Deck(deck: [_card('a')], answers: [], stints: []));
    await settle(tester);

    final PageEnv env = kit.asked.single;
    expect(env.size.width, greaterThan(0));
    expect(env.corner, kCardCorner);
    expect(env.subject?.key, 'medicine');
    expect(env.subject?.name, 'Medicine');
    expect(env.language, 'en');
    expect(FakeWebSurface.made.single.told, anyElement(equals({'t': 'show'})));
  });

  testWidgets('an answer on the page is recorded as a native answer, and the '
      'card stays face up for the page to show why', (tester) async {
    final List<(String, String, int?)> answers = [];
    await tester.pumpWidget(
      _Deck(deck: [_card('a')], answers: answers, stints: []),
    );
    await settle(tester);
    final FakeWebSurface page = FakeWebSurface.made.single;

    // Before it is answered, a tap the page left alone does not turn it:
    // a card that asks is answered first, as every card is.
    page.say(const PageTap());
    await settle(tester);
    expect(_back(), findsNothing);

    page.say(const PageAnswer(choice: 'Salt water', correct: true, sure: 74));
    await settle(tester);
    expect(answers, [('a', '1|Salt water', 70)]);
    expect(_back(), findsNothing);

    // Answered, a tap on nothing still turns nothing: the page has turned
    // itself and drawn its own why, and the app's back would only change
    // the card's colour and say it again in words.
    page.say(const PageTap());
    await settle(tester);
    expect(_back(), findsNothing);
  });

  testWidgets('a card that only tells turns at the first tap', (tester) async {
    await tester.pumpWidget(
      _Deck(
        deck: [_card('a', challenge: const NoChallenge())],
        answers: [],
        stints: [],
      ),
    );
    await settle(tester);
    FakeWebSurface.made.single.say(const PageFlip());
    await settle(tester);
    expect(_back(), findsOneWidget);
  });

  testWidgets('read back on the deck viewer, a page passed by can be '
      'answered once, and its answer then stands', (tester) async {
    final List<(String, String, int?)> answers = [];
    await tester.pumpWidget(
      _Deck(deck: [_card('a')], answers: answers, stints: [], answering: false),
    );
    await settle(tester);
    FakeWebSurface.made.single.say(
      const PageAnswer(choice: 'Vaccine', correct: false, sure: 90),
    );
    await settle(tester);
    expect(answers, hasLength(1));
    FakeWebSurface.made.single.say(
      const PageAnswer(choice: 'Other', correct: true, sure: 50),
    );
    await settle(tester);
    expect(answers, hasLength(1), reason: 'the first answer stands');
  });

  testWidgets('two pages at most: the card on top and the one under it, '
      'and a page done with its card sends it on', (tester) async {
    final List<CardStint> stints = [];
    final List<Pill> deck = [for (final id in 'abcd'.split('')) _card(id)];
    await tester.pumpWidget(_Deck(deck: deck, answers: [], stints: stints));
    await settle(tester);

    expect(WebSurfaces.live, 2);
    expect(FakeWebSurface.made.map((f) => f.html), [
      '<assembled>${deck[0].web!.html}',
      '<assembled>${deck[1].web!.html}',
    ]);
    // The one underneath plays its entrance out of sight, then holds still
    // on its end, so it comes up whole.
    final FakeWebSurface first = FakeWebSurface.made[0];
    final FakeWebSurface second = FakeWebSurface.made[1];
    expect(second.told, anyElement(equals({'t': 'show'})));
    await tester.pump(WebCardPage.entrance);
    expect(second.told.last, {'t': 'hide'});

    first.say(const PageDone());
    await settle(tester);
    await settle(tester);

    expect(stints.single.exit, 'done');
    expect(stints.single.thrown, isTrue);
    expect(first.told.last, {'t': 'hide'});
    expect(first.disposed, isTrue);
    // The next one was ready when it came up: no new page for it, its own
    // shown; and the one after it is drawn now.
    expect(second.loads, 1);
    expect(second.told, anyElement(equals({'t': 'show'})));
    expect(FakeWebSurface.made, hasLength(3));
    expect(WebSurfaces.live, 2);
  });

  testWidgets('a page that never draws is given up on: the card is read '
      'like one that only tells', (tester) async {
    readyOnLoad = false;
    await tester.pumpWidget(_Deck(deck: [_card('a')], answers: [], stints: []));
    await settle(tester);
    await tester.pump(WebCardPage.patience);
    await settle(tester);

    expect(find.text('Tap to reveal'), findsOneWidget);
    await tester.tap(find.text('Tap to reveal'));
    await settle(tester);
    expect(_back(), findsOneWidget);
  });

  testWidgets('a page that draws late, once the card stands without it, '
      'still takes its place', (tester) async {
    readyOnLoad = false;
    final List<(String, String, int?)> answers = [];
    await tester.pumpWidget(
      _Deck(deck: [_card('a')], answers: answers, stints: []),
    );
    await settle(tester);
    await tester.pump(WebCardPage.patience);
    await settle(tester);
    expect(find.text('Tap to reveal'), findsOneWidget);
    final FakeWebSurface page = FakeWebSurface.made.single;
    expect(page.disposed, isFalse, reason: 'still drawing, out of sight');

    page.say(const PageReady());
    await settle(tester);
    expect(find.text('Tap to reveal'), findsNothing);
    expect(page.told, anyElement(equals({'t': 'show'})));
    // The card is the page's again: it answers there.
    page.say(const PageAnswer(choice: 'Salt water', correct: true, sure: 74));
    await settle(tester);
    expect(answers, hasLength(1));
  });

  testWidgets('and one that draws once the reader has turned the card leaves '
      'it as it was read', (tester) async {
    readyOnLoad = false;
    await tester.pumpWidget(_Deck(deck: [_card('a')], answers: [], stints: []));
    await settle(tester);
    await tester.pump(WebCardPage.patience);
    await settle(tester);
    await tester.tap(find.text('Tap to reveal'));
    await settle(tester);
    expect(_back(), findsOneWidget);

    FakeWebSurface.made.single.say(const PageReady());
    await settle(tester);
    expect(_back(), findsOneWidget);
  });

  group('a card that names its page', () {
    late List<String> asked;
    String? Function(Uri url) answer = (url) => '<p>${url.path}</p>';

    setUp(() {
      asked = [];
      answer = (url) => '<p>${url.path}</p>';
      CardPages.instance = CardPages(
        store: MemoryPageStore(),
        fetch: (url) async {
          asked.add(url.path);
          return answer(url);
        },
      );
    });
    tearDown(() => CardPages.instance = CardPages());

    testWidgets('is drawn from its page, fetched when it is near, and the '
        'next few are fetched before the reader gets to them', (tester) async {
      final List<Pill> deck = [
        for (final id in 'abcdefgh'.split('')) _named('medicine-$id'),
      ];
      await tester.pumpWidget(_Deck(deck: deck, answers: [], stints: []));
      await settle(tester);

      expect(FakeWebSurface.made.map((f) => f.html), [
        '<assembled><p>/cards/pages/medicine-a.html</p>',
        '<assembled><p>/cards/pages/medicine-b.html</p>',
      ]);
      // Two live, four more on their way: a card arrives with its page.
      expect(asked.toSet(), {
        for (final id in 'abcdef'.split('')) '/cards/pages/medicine-$id.html',
      });
      expect(asked, hasLength(6), reason: 'each page fetched once');
      expect(CardPages.instance.inHand(deck[5].web!), isTrue);
      expect(CardPages.instance.inHand(deck[6].web!), isFalse);

      FakeWebSurface.made[0].say(const PageDone());
      await settle(tester);
      await settle(tester);
      // The card after the next was already in hand: nothing waited on.
      expect(
        FakeWebSurface.made.last.html,
        '<assembled><p>/cards/pages/medicine-c.html</p>',
      );
      expect(asked, contains('/cards/pages/medicine-g.html'));
      expect(asked.where((a) => a.endsWith('medicine-c.html')), hasLength(1));
    });

    testWidgets('is drawn natively when its page cannot be had', (
      tester,
    ) async {
      answer = (_) => null;
      await tester.pumpWidget(
        _Deck(deck: [_named('medicine-a')], answers: [], stints: []),
      );
      await settle(tester);

      expect(FakeWebSurface.made.single.loads, 0, reason: 'nothing to load');
      expect(find.text('Tap to reveal'), findsOneWidget);
      await tester.tap(find.text('Tap to reveal'));
      await settle(tester);
      expect(_back(), findsOneWidget);
    });
  });

  testWidgets('taps go to the page, and on a card that takes drags, every '
      'touch that starts where the page holds the finger', (tester) async {
    await tester.pumpWidget(
      _Deck(
        deck: [
          _card('a', touch: WebTouch.drags),
          _card('b'),
        ],
        answers: [],
        stints: [],
      ),
    );
    await settle(tester);
    final FakeWebSurface page = FakeWebSurface.made.first;
    page.say(const PageZones([Rect.fromLTWH(20, 200, 300, 120)]));

    expect(page.gestures, hasLength(2));
    final List<OneSequenceGestureRecognizer> made = [
      for (final f in page.gestures) f.constructor(),
    ];
    final TapGestureRecognizer tap = made
        .whereType<TapGestureRecognizer>()
        .single;
    expect(
      tap.onTap,
      isNotNull,
      reason: 'a tap recogniser with nothing to do never enters the arena',
    );
    final PageZoneRecognizer zone = made.whereType<PageZoneRecognizer>().single;
    expect(
      zone.isPointerAllowed(const PointerDownEvent(position: Offset(100, 250))),
      isTrue,
    );
    expect(
      zone.isPointerAllowed(const PointerDownEvent(position: Offset(100, 40))),
      isFalse,
    );
    for (final r in made) {
      r.dispose();
    }
    // A card that takes only taps is drawn with only the tap.
    expect(FakeWebSurface.made[1].gestures, hasLength(1));
    expect(
      pageGestures(WebTouch.taps, zones: () => const []).single.type,
      TapGestureRecognizer,
    );
  });
}
