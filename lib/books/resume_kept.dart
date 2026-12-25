/// The one thing being listened to, kept on the phone so it can be offered
/// again after the app is closed (lib/books/resume_dock.dart). A file of its
/// own, so the players can keep it without knowing who shows it.
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../remote/knobs.dart';

/// For how many days what was left halfway is offered again over the tab
/// bar (`resume.days`); at none, never.
const RemoteNumber kResumeDays = RemoteNumber(
  'resume.days',
  fallback: 7,
  min: 0,
  max: 60,
);

enum ResumeKind { book, lesson }

@immutable
class ResumeItem {
  const ResumeItem(this.kind, this.id, this.at);

  final ResumeKind kind;
  final String id;

  /// When it was last started.
  final DateTime at;

  bool get fresh =>
      kResumeDays.value > 0 &&
      DateTime.now().difference(at) < Duration(days: kResumeDays.value);

  String encode() => '${kind.name}|${at.millisecondsSinceEpoch}|$id';

  static ResumeItem? decode(String? raw) {
    final List<String> p = raw?.split('|') ?? const [];
    if (p.length != 3 || p[2].isEmpty) return null;
    final ResumeKind? kind = ResumeKind.values.asNameMap()[p[0]];
    final int? at = int.tryParse(p[1]);
    if (kind == null || at == null) return null;
    return ResumeItem(kind, p[2], DateTime.fromMillisecondsSinceEpoch(at));
  }
}

abstract final class ResumeKept {
  static const String _key = 'knowit.resume';

  static final ValueNotifier<ResumeItem?> item = ValueNotifier<ResumeItem?>(
    null,
  );

  /// Reads what the last run left.
  static void restore(SharedPreferences prefs) =>
      item.value = ResumeItem.decode(prefs.getString(_key));

  /// [id] has started playing.
  static Future<void> keep(ResumeKind kind, String id) async {
    item.value = ResumeItem(kind, id, DateTime.now());
    await _write();
  }

  /// Nothing is waiting any more: heard to its end, or put away. With
  /// [kind] (and [id]), only when that is what was waiting.
  static Future<void> clear([ResumeKind? kind, String? id]) async {
    final ResumeItem? was = item.value;
    if (was == null) return;
    if (kind != null && was.kind != kind) return;
    if (id != null && was.id != id) return;
    item.value = null;
    await _write();
  }

  static Future<void> _write() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final ResumeItem? now = item.value;
      if (now == null) {
        await prefs.remove(_key);
      } else {
        await prefs.setString(_key, now.encode());
      }
    } catch (_) {
      // No storage: it is only not offered again.
    }
  }
}
