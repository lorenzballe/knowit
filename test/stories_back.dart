// The bank with a retired format dealt again: the stories, the charts that
// mislead.
//
// The owner threw out every true story written to be played, and every chart
// that misleads, on 28 December 2026 (docs/cards/scelte-owner.json): the ones
// that are made later take their place. The way each is dealt, opened and
// played stays in the app, and its tests stand on the cards that were, laid
// back into a copy of the bank.
import 'dart:convert';

import 'package:astuto/data/embedded_bank.dart';
import 'package:astuto/data/pill_bank.dart';

/// The bank the app ships, every retired card of [scene] dealt again.
BankBundle bankWith(String scene) {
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
final BankBundle bankWithStories = bankWith('story');
