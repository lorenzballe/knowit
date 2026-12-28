// The bank with its retired stories dealt again.
//
// The owner threw out every true story written to be played on 28 December
// 2026 (docs/cards/scelte-owner.json): the stories that are written later
// take their place. The way a story is dealt, opened and played stays in
// the app, and its tests stand on the stories that were, laid back into a
// copy of the bank.
import 'dart:convert';

import 'package:astuto/data/embedded_bank.dart';
import 'package:astuto/data/pill_bank.dart';

/// The bank the app ships, every retired card of [scene] dealt again.
BankBundle _again(String scene) {
  final Map<String, Object?> doc =
      jsonDecode(kEmbeddedBank) as Map<String, Object?>;
  return BankBundle.parse(
    jsonEncode({
      ...doc,
      'cards': [
        for (final Object? raw in doc['cards']! as List)
          if (raw is Map<String, Object?> &&
              raw['disabled'] == true &&
              raw['scene'] is Map &&
              (raw['scene']! as Map)['type'] == scene)
            {...raw}..remove('disabled')
          else
            raw,
      ],
    }),
  );
}

/// Parsed once for a test file: the bank is large.
final BankBundle bankWithStories = _again('story');
