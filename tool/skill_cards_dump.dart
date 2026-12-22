// The first cards of every skill, in words, to read whether they belong.
//   flutter test tool/skill_cards_dump.dart
import 'package:astuto/data/learn_for.dart';
import 'package:astuto/data/skill_levels.dart';
import 'package:astuto/data/skills.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test/explore/core_harness.dart';

void main() {
  testWidgets('dump', (tester) async {
    final app = await tester.runAsync(() => readyApp({}));
    for (final Skill s in Skill.values) {
      final all = learnForCards(s, app!.today, const {}, count: 1 << 20);
      // ignore: avoid_print
      print('## ${s.name} ${all.length} core '
          '${all.where((p) => s.nearnessOf(p) == 0).length}');
      for (final p in all.take(7)) {
        // ignore: avoid_print
        print('  [${p.genre}] ${p.question}');
      }
    }
  });
}
