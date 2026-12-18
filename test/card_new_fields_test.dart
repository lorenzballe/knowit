import 'package:flutter_test/flutter_test.dart';
import 'package:astuto/data/card_json.dart';

Map<String, Object?> _card(Map<String, Object?> extra) => {
  'id': 'space-x1',
  'topic': 'space',
  'kind': 'read',
  'question': 'Why two tides?',
  'answer': 'Two bulges.',
  'move': 'Look twice.',
  'source': 'NOAA',
  ...extra,
};

void main() {
  test('the new optional fields read and round-trip', () {
    final raw = _card({
      'skills': ['science', 'numbers'],
      'origin': {
        'platform': 'youtube',
        'channel': 'Sea Science',
        'video_id': 'abc',
        'start_s': 61,
        'end_s': 95,
      },
      'signal': 2.5,
      'score': 4,
      'expires': '2027-01-31',
    });
    final p = cardFromJson(raw);
    expect(p.skills, ['science', 'numbers']);
    expect(p.origin!.videoId, 'abc');
    expect(p.signal, 2.5);
    expect(p.score, 4);
    expect(p.isExpiredOn(DateTime(2027, 1, 31)), isFalse);
    expect(p.isExpiredOn(DateTime(2027, 2, 1)), isTrue);
    final back = cardToJson(p);
    for (final k in ['skills', 'origin', 'signal', 'score', 'expires']) {
      expect(back[k], raw[k], reason: k);
    }
  });

  test('an old card without them is unchanged', () {
    final p = cardFromJson(_card({}));
    expect(p.skills, isEmpty);
    expect(p.origin, isNull);
    expect(p.isExpiredOn(DateTime(2099)), isFalse);
    expect(cardToJson(p).containsKey('expires'), isFalse);
  });
}
