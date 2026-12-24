import 'package:astuto/data/topics.dart';
import 'package:astuto/theme.dart';
import 'package:astuto/widgets/card_edge.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// On the day paper no subject may be written in the paper's own colour:
// Thinking's white was, and its cards melted into the page.
void main() {
  tearDown(() => DayGround.on = false);

  test('by day Thinking stands off the paper and its ink reads on it', () {
    DayGround.on = true;
    final TopicStyle thinking = kTopics['thinking']!;
    expect(
      colourContrast(thinking.color, Palette.light.surface),
      greaterThan(7),
    );
    expect(colourContrast(thinking.color, thinking.ink), greaterThan(7));
  });

  test('by night it keeps its white', () {
    expect(kTopics['thinking']!.color, kThinkingWhite);
    expect(kTopics['thinking']!.ink, const Color(0xFF10100C));
  });

  test('the other subjects are the same on both', () {
    for (final MapEntry<String, TopicStyle> e in kTopics.entries) {
      if (e.key == 'thinking') continue;
      DayGround.on = false;
      final Color night = e.value.color;
      DayGround.on = true;
      expect(e.value.color, night, reason: e.key);
    }
  });
}
