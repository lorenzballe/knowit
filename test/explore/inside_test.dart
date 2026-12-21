// Inside your subjects: the themes a subject is made of, on Explore.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:astuto/explore/explore_block.dart';
import 'package:astuto/state/app_state.dart';

import 'core_harness.dart';

void main() {
  testWidgets('the shelf shows themes of the mix, a tile each', (tester) async {
    final AppState app = await readyApp();
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({'id': 'inside', 'block': 'inside'}),
    ]);
    expect(find.text('Inside your subjects'), findsNothing);
    await pumpSections(tester, CoreHost(app), [
      ExploreSection.fromJson({
        'id': 'inside',
        'block': 'inside',
        'everywhere': true,
      }),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text('Inside your subjects'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey &&
            '${(w.key! as ValueKey).value}'.startsWith('inside-'),
      ),
      findsWidgets,
    );
  });

  testWidgets('narrowed to a subject, only its themes', (tester) async {
    final AppState app = await readyApp();
    await pumpSections(tester, CoreHost(app, subject: 'science'), [
      ExploreSection.fromJson({'id': 'inside', 'block': 'inside'}),
    ]);
    expect(tester.takeException(), isNull);
    expect(find.text('Inside your subjects'), findsNothing);
    for (final Element e
        in find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey &&
                  '${(w.key! as ValueKey).value}'.startsWith('inside-'),
            )
            .evaluate()) {
      expect(
        '${(e.widget.key! as ValueKey).value}',
        startsWith('inside-science.'),
      );
    }
  });
}
