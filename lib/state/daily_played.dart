import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// What the reader answered on the things of the day that are played where
/// they stand (lib/explore/blocks/core/daily_card_play.dart and
/// daily_card_poll.dart), by the item's name; which answers they have been
/// told since, and which are still to come. On this phone only.
class DailyPlayed {
  DailyPlayed._();

  static const String _key = 'daily.played';
  static const int _most = 800;
  static Map<String, num>? _all;

  static Future<void> load() async {
    if (_all != null) return;
    final Map<String, num> read = {};
    final Map<String, String> owed = {};
    try {
      final SharedPreferences kept = await SharedPreferences.getInstance();
      if (jsonDecode(kept.getString(_owing) ?? '{}')
          case final Map<String, Object?> days) {
        for (final MapEntry(:key, :value) in days.entries) {
          if (value is String) owed[key] = value;
        }
      }
      final Object? raw = jsonDecode(kept.getString(_key) ?? '{}');
      if (raw is Map) {
        for (final MapEntry(:key, :value) in raw.entries) {
          if (key is String && value is num) read[key] = value;
        }
      }
    } catch (_) {
      // Nothing kept, or nothing readable: played afresh.
    }
    _all ??= read;
    _owed ??= owed;
  }

  /// Whether what was played has been read.
  static bool get known => _all != null;

  static num? of(String id) => _all?[id];

  static Future<void> keep(String id, num what) async {
    final Map<String, num> all = _all ??= {};
    all[id] = what;
    while (all.length > _most) {
      all.remove(all.keys.first);
    }
    final SharedPreferences kept = await SharedPreferences.getInstance();
    await kept.setString(_key, jsonEncode(all));
  }

  /// The day the reader was told the answer of [id], where it came out
  /// after they had said; as `dateKey` writes it.
  static String? toldOn(String id) => _day(_all?['told~$id']);

  static Future<void> tell(String id, String day) =>
      keep('told~$id', int.parse(day.replaceAll('-', '')));

  /// The day the reader answered [id], as `dateKey` writes it.
  static String? saidOn(String id) => _day(_all?['said~$id']);

  static Future<void> sayOn(String id, String day) =>
      keep('said~$id', int.parse(day.replaceAll('-', '')));

  static String? _day(num? kept) => kept == null
      ? null
      : '$kept'.replaceFirstMapped(
          RegExp(r'^(\d{4})(\d{2})(\d{2})$'),
          (m) => '${m[1]}-${m[2]}-${m[3]}',
        );

  /// The question whose answer comes out on [day] to a reader who has
  /// answered it: what that day's notification is about.
  static String? owedOn(String day) => _owed?[day];

  static Future<void> owe(String day, String question) async {
    final Map<String, String> all = _owed ??= {};
    all[day] = question;
    while (all.length > 20) {
      all.remove(all.keys.first);
    }
    final SharedPreferences kept = await SharedPreferences.getInstance();
    await kept.setString(_owing, jsonEncode(all));
  }

  static const String _owing = 'daily.owed';
  static Map<String, String>? _owed;

  @visibleForTesting
  static void reset() {
    _all = null;
    _owed = null;
  }
}
