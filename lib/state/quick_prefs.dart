/// The phone's own store, written behind the reader's back.
///
/// What a reader does is in memory the moment they do it; the store is only
/// for the next opening. But the app told its screens once each write had
/// come back from the phone, and a card read makes four of them one after
/// the other: the page the reader came back to was drawn with the old news
/// first (29 December 2026). Here a write begins at once, in the order it is
/// asked for, and nothing waits for it: the value is there to be read, and
/// whoever asked goes on.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuickPrefs implements SharedPreferences {
  QuickPrefs(this._disk);

  final SharedPreferences _disk;

  /// [SharedPreferences] has the value in hand as the write begins; the
  /// phone takes it down after. One that fails is said in the log and is
  /// tried again with the next change of the same thing: the reader keeps
  /// what they did either way, for as long as the app is open.
  static Future<bool> _begun(String key, Future<bool> write) {
    unawaited(
      write.then<void>(
        (_) {},
        onError: (Object error) =>
            debugPrint('Astute: "$key" was not written: $error'),
      ),
    );
    return Future<bool>.value(true);
  }

  @override
  Future<bool> setBool(String key, bool value) =>
      _begun(key, _disk.setBool(key, value));

  @override
  Future<bool> setInt(String key, int value) =>
      _begun(key, _disk.setInt(key, value));

  @override
  Future<bool> setDouble(String key, double value) =>
      _begun(key, _disk.setDouble(key, value));

  @override
  Future<bool> setString(String key, String value) =>
      _begun(key, _disk.setString(key, value));

  @override
  Future<bool> setStringList(String key, List<String> value) =>
      _begun(key, _disk.setStringList(key, value));

  @override
  Future<bool> remove(String key) => _begun(key, _disk.remove(key));

  // Emptying the store and reading it again are waited for: what follows
  // them starts from what is there.
  @override
  Future<bool> clear() => _disk.clear();

  @override
  Future<void> reload() => _disk.reload();

  @override
  Future<bool> commit() async => true;

  @override
  Set<String> getKeys() => _disk.getKeys();

  @override
  Object? get(String key) => _disk.get(key);

  @override
  bool? getBool(String key) => _disk.getBool(key);

  @override
  int? getInt(String key) => _disk.getInt(key);

  @override
  double? getDouble(String key) => _disk.getDouble(key);

  @override
  String? getString(String key) => _disk.getString(key);

  @override
  List<String>? getStringList(String key) => _disk.getStringList(key);

  @override
  bool containsKey(String key) => _disk.containsKey(key);
}
