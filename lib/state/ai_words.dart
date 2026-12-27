import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics.dart';

/// Whether what is the reader's own may go to Claude, Anthropic's AI: the
/// words they write to the assistant (Go deeper, the news), and their week's
/// numbers for the week's note. Never the name either way (functions/src/
/// ask.ts, coach.ts).
///
/// Asked the first time something of theirs would go (mayAskClaude,
/// lib/widgets/ai_words_sheet.dart), kept on this phone, and changed under
/// Profile. What sends only a card's id, the same for every reader, needs no
/// answer: the card said simply, its two sides, an example, a new question.
abstract final class AiWords {
  static const _key = 'knowit.aiWords';

  /// The reader's answer; null until they have given one.
  static final ValueNotifier<bool?> answer = ValueNotifier<bool?>(null);

  static SharedPreferences? _prefs;

  /// Whether they may go: only after a yes.
  static bool get allowed => answer.value ?? false;

  /// Reads the answer kept on this phone.
  static void load(SharedPreferences prefs) {
    _prefs = prefs;
    answer.value = prefs.getBool(_key);
  }

  /// [from] is where it was answered: `card`, `news`, `week` or `profile`.
  static Future<void> set(bool yes, {required String from}) async {
    if (answer.value == yes) return;
    answer.value = yes;
    Analytics.capture('ai words answered', {'on': yes, 'from': from});
    await _prefs?.setBool(_key, yes);
  }
}
