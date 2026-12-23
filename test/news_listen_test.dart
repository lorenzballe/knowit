// The small play on a news card says what the voice does with that story:
// nothing, being fetched, or speaking (lib/widgets/news/news_listen_mark.dart).
//
//   flutter test test/news_listen_test.dart
import 'package:astuto/courses/voice.dart';
import 'package:astuto/data/pill_bank.dart';
import 'package:astuto/models/pill.dart';
import 'package:astuto/widgets/news/news_listen_mark.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('it turns while the voice is fetched, then pauses, then plays; '
      'another story\'s mark stays still', (tester) async {
    final VoicePlayer v = VoicePlayer.instance;
    final Pill mine = PillBank.live[0], other = PillBank.live[1];
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            for (final Pill p in [mine, other])
              NewsListenMark(id: p.id, size: 24, color: Colors.black),
          ],
        ),
      ),
    );
    int icons(IconData i) => find.byIcon(i).evaluate().length;
    final int still = icons(Icons.play_arrow_rounded);
    expect(still, 2);
    v.debugShowStory(mine, 'x', playing: true);
    await tester.pump();
    expect(icons(Icons.pause_rounded), 1);
    expect(icons(Icons.play_arrow_rounded), 1);
    v.debugShowStory(mine, 'x', playing: false);
    v.loading = true;
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    v.notifyListeners();
    await tester.pump();
    expect(icons(Icons.pause_rounded), 0);
    expect(icons(Icons.play_arrow_rounded), 1);
    v.loading = false;
    v.debugShowStory(mine, 'x', playing: false);
    await tester.pump();
    expect(icons(Icons.play_arrow_rounded), 2);
  });
}
