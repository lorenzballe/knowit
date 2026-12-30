/// Screens of ours, whole, from the server (`pages`, remote/pages/<id>/,
/// docs/REMOTE.md): pages made with the card kit, published beside the
/// cards' and shown where the build has a place for one
/// (lib/screens/remote_page_screen.dart) — a new thing to read or to play, a
/// step of a path, what a message opens, or a screen of the build's drawn
/// again.
///
/// A page is on the phone before anything leads to it: every one the document
/// names is fetched as the document arrives and kept, and until it is in hand
/// nothing that opens it is shown. Its name carries the hash of what is in
/// it, so a changed page is another page (lib/data/card_pages.dart).
///
/// Never what is bought, nor who the reader is: a page is told how far they
/// are, and nothing that says who they are ([PageReader] in
/// lib/widgets/web/page_messages.dart), and it has no road to the network.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart' show Color;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/card_pages.dart';
import '../models/pill.dart' show WebFace;
import '../widgets/web/web_surface.dart' show WebSurfaces;
import 'remote.dart';
import 'remote_screens.dart' show remoteText;
import 'style.dart' show colourOf;

/// One of them, as the document names it.
@immutable
class RemotePage {
  const RemotePage({
    required this.id,
    required this.face,
    this.title,
    this.bar = true,
    this.light,
    this.dark,
    this.asks = const {},
  });

  final String id;

  /// Where it is.
  final WebFace face;

  /// Its name, by language: what a screen reader hears of it.
  final Object? title;

  /// Whether the app lays its own way out over it. A page that draws one
  /// says so; the phone's own way back is always there.
  final bool bar;

  /// The ground it is drawn on, by day and by night, where it is not the
  /// app's: what stands there until its first frame.
  final Color? light;
  final Color? dark;

  /// What it asks readers and shows everybody's answers to, by name, with
  /// how many answers each has (page_answers.dart).
  final Map<String, int> asks;

  String? titleIn(String language) => remoteText(title, language, max: 60);

  static RemotePage? read(String id, Object? raw) {
    if (raw is! Map) return null;
    final Object? page = raw['page'], ground = raw['ground'];
    final Object? asks = raw['asks'];
    if (page is! String || !_ours.hasMatch(page)) return null;
    return RemotePage(
      id: id,
      face: WebFace(page: page),
      title: raw['title'],
      bar: raw['bar'] != false,
      light: colourOf(ground is Map ? ground['light'] : ground),
      dark: colourOf(ground is Map ? ground['dark'] : ground),
      asks: {
        if (asks is Map)
          for (final MapEntry<Object?, Object?> e in asks.entries)
            if ((e.key, e.value) case (final String ask, final int answers)
                when answers > 1 && answers <= 20)
              ask: answers,
      },
    );
  }

  /// A file beside the cards', and never an address of its own.
  static final RegExp _ours = RegExp(r'^\w[\w/-]*\.html(\?v=\w+)?$');
}

/// The pages of the document in force.
abstract final class RemotePages {
  static RemoteConfig? _of;
  static Map<String, RemotePage> _now = const {};

  /// What is in each, for the ones on this phone.
  static final Map<String, String> _held = {};

  /// Up by one as a page lands: what was waiting for it can be shown.
  static final ValueNotifier<int> landed = ValueNotifier(0);

  static Map<String, RemotePage> get now {
    final RemoteConfig config = Remote.config;
    if (!identical(config, _of)) {
      _of = config;
      _now = {
        for (final MapEntry<String, Object?> e in config.part('pages').entries)
          if (RemotePage.read(e.key, e.value) case final RemotePage p) e.key: p,
      };
    }
    return _now;
  }

  /// The page [id], where it can be shown now: named by the document, on this
  /// phone, and a phone that shows pages.
  static RemotePage? ready(String? id) {
    final RemotePage? page = now[id];
    return page != null &&
            _held.containsKey(page.face.page) &&
            WebSurfaces.available
        ? page
        : null;
  }

  /// What is in [page].
  static String? html(RemotePage page) => _held[page.face.page];

  static bool _watching = false;

  /// Has every page of the document on the phone, now and as it changes.
  static void watch() {
    if (!_watching) {
      _watching = true;
      Remote.revision.addListener(() => unawaited(fetch()));
    }
    unawaited(fetch());
  }

  /// Fetches what the document names and this phone has not got. One that
  /// cannot be had is tried again at the next document, or the next launch.
  static Future<void> fetch() async {
    for (final RemotePage page in now.values.toList()) {
      final String ref = page.face.page!;
      if (_held.containsKey(ref)) continue;
      try {
        final String html = await CardPages.instance.html(page.face);
        _held[ref] = html;
        landed.value++;
      } catch (error) {
        debugPrint('Astute: the page ${page.id} did not arrive: $error');
      }
    }
  }

  // ── What a page keeps ────────────────────────────────────────────────

  static const String _kKept = 'knowit.page.';

  /// The most a page may keep, as JSON: where a game was left, what was
  /// ticked. Not a store of its own.
  static const int kMost = 4000;

  static final Map<String, Object?> _notes = {};

  /// What [id] last asked to be kept, or null.
  static Object? keptBy(String id) => _notes[id];

  /// Reads what this phone keeps for the pages.
  static void restore(SharedPreferences prefs) {
    _prefs = prefs;
    for (final String key in prefs.getKeys()) {
      if (!key.startsWith(_kKept)) continue;
      try {
        _notes[key.substring(_kKept.length)] = jsonDecode(
          prefs.getString(key) ?? 'null',
        );
      } catch (_) {}
    }
  }

  static SharedPreferences? _prefs;

  static void keep(String id, Object? value) {
    final String said = jsonEncode(value);
    if (said.length > kMost) return;
    _notes[id] = value;
    _prefs?.setString('$_kKept$id', said);
  }

  /// Puts [html] in hand under the page [id], or empties everything. Tests
  /// and cameras, and nothing else.
  @visibleForTesting
  static void holdForTest([Map<String, String> html = const {}]) {
    _held.clear();
    _notes.clear();
    _prefs = null;
    for (final MapEntry(:key, :value) in html.entries) {
      if (now[key]?.face.page case final String ref) _held[ref] = value;
    }
  }
}
