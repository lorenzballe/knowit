// How the app is dressed, from the server (lib/remote/style.dart,
// lib/widgets/dress.dart, docs/REMOTE.md): what a document may say of the
// letters, the room, the colours and the pace, what of it is let through, and
// that it reaches the screen it names and no other.

import 'package:astuto/data/topics.dart';
import 'package:astuto/remote/remote.dart';
import 'package:astuto/remote/style.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/dress.dart' show dressedPage, standIn;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void _say(Map<String, Object?> style) => Remote.adopt(
  RemoteConfig(
    schema: kRemoteSchema,
    hash: 'style-${style.hashCode}',
    parts: {'style': style},
  ),
);

/// A page with a name, as every page of the app's is.
class _Page extends StatelessWidget implements NamedScreen {
  const _Page(this.screenName);

  @override
  final String screenName;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.p.surface,
    child: Pad(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('title', style: AppText.display(size: 34)),
          const Gap(24),
          Container(
            key: const ValueKey('box'),
            height: 40,
            decoration: BoxDecoration(borderRadius: rounded(22)),
          ),
          const Row(
            children: [
              Gap.across(8),
              SizedBox(key: ValueKey('at')),
            ],
          ),
        ],
      ),
    ),
  );
}

Future<void> _show(WidgetTester tester, String name) => tester.pumpWidget(
  MaterialApp(
    theme: buildAstutoTheme(Brightness.dark),
    home: Builder(builder: (context) => dressedPage(_Page(name))),
  ),
);

double _letters(WidgetTester tester) {
  final RenderBox box = tester.renderObject(find.text('title'));
  return box.size.height;
}

void main() {
  tearDown(() {
    Remote.reset();
    standIn = null;
  });

  group('sizes', () {
    test('one size by itself, or a share of all', () {
      final Sizes sizes = Sizes.read({'34': 30, '*': 0.9});
      expect(sizes(34), 30);
      expect(sizes(20), 18);
      expect(Sizes.read(1.1)(10), closeTo(11, 1e-9));
    });

    test('what is no size, or is far from the one built, is not heard', () {
      expect(Sizes.read(null).isSame, isTrue);
      expect(Sizes.read('big').isSame, isTrue);
      expect(Sizes.read({'*': 3}).isSame, isTrue);
      expect(Sizes.read({'34': 'x', 'x': 4, '-2': 3}).isSame, isTrue);
      // A letter 34 high may not become 3, nor 340; none at all is a choice.
      expect(Sizes.read({'34': 3}).isSame, isTrue);
      expect(Sizes.read({'34': 340}).isSame, isTrue);
      expect(Sizes.read({'24': 0})(24), 0);
    });

    test('a screen in another has its own, and not both', () {
      const TextScaler reader = TextScaler.linear(1.5);
      final Sizes outer = Sizes.read({'34': 30}), inner = Sizes.read(0.9);
      final TextScaler first = LettersOf.on(reader, outer);
      expect(first.scale(34), 45);
      expect(LettersOf.on(first, inner).scale(10), closeTo(13.5, 1e-9));
      expect(LettersOf.on(first, Sizes.same), reader);
    });
  });

  group('the document', () {
    test('is read once, and is the same one while it says the same', () {
      _say({'pace': 120});
      final AppStyle first = AppStyle.now;
      expect(first.pace, 120);
      Remote.adopt(
        RemoteConfig(
          schema: kRemoteSchema,
          hash: 'other',
          parts: {
            'style': {'pace': 120},
          },
        ),
      );
      expect(identical(AppStyle.now, first), isTrue);
      _say({'pace': 80});
      expect(AppStyle.now.pace, 80);
    });

    test('a pace, a colour or a mark that cannot be is left out', () {
      final AppStyle style = AppStyle.read({
        'pace': 900,
        'colours': {
          'light': {'surface': '#FAF6EE', 'ink': 'black'},
        },
        'subjects': {
          'art': {'colour': '#FF00A8', 'mark': '"/><script>'},
          'space': {'mark': 'M4 4L20 20'},
        },
        'screens': {
          'saved': {'page': ''},
        },
      });
      expect(style.pace, 100);
      expect(style.light, {'surface': const Color(0xFFFAF6EE)});
      expect(style.subjects['art']!.mark, isNull);
      expect(style.subjects['space']!.mark, 'M4 4L20 20');
      expect(style.screen('saved').page, isNull);
      expect(style.screen('nowhere'), same(ScreenStyle.asBuilt));
    });

    test('a subject takes its colour, and the order says who comes first', () {
      final Color built = kTopics['art']!.color;
      final List<String> order = [...kTopicOrder];
      _say({
        'subjects': {
          'art': {'colour': '#FF5FC4', 'ink': '#10100C'},
        },
        'order': ['music', 'art'],
      });
      expect(kTopics['art']!.color, const Color(0xFFFF5FC4));
      expect(kTopics['art']!.ink, const Color(0xFF10100C));
      expect(kTopicOrder.take(2), ['music', 'art']);
      expect(kTopicOrder.toSet(), order.toSet());
      expect(kTopicOrder, hasLength(order.length));
      Remote.reset();
      expect(kTopics['art']!.color, built);
      expect(kTopicOrder, order);
    });
  });

  group('a screen', () {
    testWidgets('as built, when nothing is said', (tester) async {
      await _show(tester, 'saved');
      expect(tester.getTopLeft(find.text('title')).dx, 24);
      final double gap =
          tester.getTopLeft(find.byKey(const ValueKey('box'))).dy -
          tester.getBottomLeft(find.text('title')).dy;
      expect(gap, 24);
      expect(tester.getTopLeft(find.byKey(const ValueKey('at'))).dx, 32);
    });

    testWidgets('takes what is said of it, and the others do not', (
      tester,
    ) async {
      await _show(tester, 'saved');
      final double built = _letters(tester);
      _say({
        'screens': {
          'saved': {
            'letters': {'34': 51},
            'gaps': {'24': 40, '8': 12},
            'margins': {'24': 16},
            'dark': {'surface': '#101820'},
          },
        },
      });
      await _show(tester, 'liked');
      expect(_letters(tester), built);
      expect(tester.getTopLeft(find.text('title')).dx, 24);

      await _show(tester, 'saved');
      expect(_letters(tester), closeTo(built * 1.5, 2));
      expect(tester.getTopLeft(find.text('title')).dx, 16);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey('box'))).dy -
            tester.getBottomLeft(find.text('title')).dy,
        40,
      );
      expect(tester.getTopLeft(find.byKey(const ValueKey('at'))).dx, 28);
      final ColoredBox ground = tester.widget(
        find
            .descendant(
              of: find.byType(_Page),
              matching: find.byType(ColoredBox),
            )
            .first,
      );
      expect(ground.color, const Color(0xFF101820));
    });

    testWidgets('what is said of the whole app reaches every screen', (
      tester,
    ) async {
      _say({
        'letters': {
          'display': {'34': 51},
        },
        'gaps': {'24': 10},
        'margins': {'24': 30},
        'corners': {'22': 10},
        'colours': {
          'dark': {'surface': '#0B0F14'},
        },
        // Said against what the whole app has: its 10 is 6 here.
        'screens': {
          'saved': {
            'gaps': {'10': 6},
          },
        },
      });
      await _show(tester, 'liked');
      final Container box = tester.widget(find.byKey(const ValueKey('box')));
      expect(
        (box.decoration! as BoxDecoration).borderRadius,
        BorderRadius.circular(10),
      );
      expect(tester.getTopLeft(find.text('title')).dx, 30);
      double gap() =>
          tester.getTopLeft(find.byKey(const ValueKey('box'))).dy -
          tester.getBottomLeft(find.text('title')).dy;
      expect(gap(), 10);
      await _show(tester, 'saved');
      expect(gap(), 6);
    });
  });

  group('a page of ours in its place', () {
    testWidgets('is asked for by the name the page gives, or the way in', (
      tester,
    ) async {
      final List<String> asked = [];
      standIn = (name, page) {
        asked.add(name);
        return name == 'saved' ? const Text('ours') : page;
      };
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Column(
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    AstuteRoute<void>(builder: (_) => const _Page('liked')),
                  ),
                  child: const Text('one'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    AstuteRoute<void>(
                      screen: 'saved',
                      builder: (_) => const Scaffold(body: Text('built')),
                    ),
                  ),
                  child: const Text('two'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('one'));
      await tester.pumpAndSettle();
      expect(find.text('title'), findsOneWidget);
      Navigator.of(tester.element(find.text('title'))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('two'));
      await tester.pumpAndSettle();
      expect(find.text('ours'), findsOneWidget);
      expect(find.text('built'), findsNothing);
      expect(asked.toSet(), {'liked', 'saved'});
    });
  });
}
