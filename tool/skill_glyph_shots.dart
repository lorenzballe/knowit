// Every skill's mark, large, to look at its drawing.
//   flutter test --update-goldens --dart-define=OUT=/dir tool/skill_glyph_shots.dart
import 'package:astuto/data/skills.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('marks', (tester) async {
    tester.view.physicalSize = const Size(1500, 520);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: ColoredBox(
          color: const Color(0xFF121214),
          child: Wrap(
            children: [
              for (final Skill s in Skill.values)
                Padding(
                  padding: const EdgeInsets.all(30),
                  child: CustomPaint(
                    size: const Size.square(190),
                    painter: SkillGlyph(s, s.colour, weight: 0.85),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('${const String.fromEnvironment('OUT')}/marks.png'),
    );
  });
}
