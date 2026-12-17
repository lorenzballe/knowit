/// Cards published from the server: the `cards` part of the remote document
/// (remote/cards/<id>/ in the repository, checked by
/// tool/remote/parts/cards.py), with their pages beside the bank on the site
/// (`https://astutetheapp.com/cards/remote/<id>.html?v=<hash>`).
///
///     {"cards": [
///       {"id": "space-sunlight-eight-minutes", "topic": "space", …,
///        "web": {"kit": 2, "label": "…",
///                "page": "remote/space-sunlight-eight-minutes.html?v=…"}},
///       {"id": "art-florence-5", "override": true, …}]}
///
/// Each card is a card of the bank's own kind, read by the bank's own
/// reader (cardFromJson), so it is a card everywhere a card is: a day played
/// by hand names it, a shelf of Explore shows it, a reader saves it, likes
/// it, answers it once, and Go deeper reads its fields. Its face is a page
/// made with the card kit, shown in the same web view and frame as the
/// bank's, offline once fetched, talking to the app only through the kit's
/// bridge.
///
/// What can go wrong falls back to what the build has:
///
/// * a card this build cannot read — a later kit, a subject it does not
///   know, a page named anywhere but `remote/` with its hash — is passed
///   over, alone;
/// * a new card whose page has not come is drawn natively, from its words,
///   like any card whose page will not come;
/// * a card in place of one of the bank's (`"override": true`) takes its
///   place only once its page is on the phone, as checked; until then, and
///   whenever its page cannot be had in time after, the bank's own page is
///   shown ([WebFace.fallback], lib/data/card_pages.dart);
/// * a card the server stops publishing still opens where a reader kept it
///   (saved, answered, today's deck), and is never offered again.
///
/// A card is not dealt unless it says `"deal": true`: it is met where the
/// server names it.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/card_json.dart';
import '../data/card_layer.dart';
import '../data/card_pages.dart';
import '../data/pill_bank.dart';
import '../models/pill.dart';
import 'remote.dart';

/// The most cards the part may publish at once; the rest are passed over.
const int kRemoteCardsMost = 60;

/// The most a published page may weigh, as the document says it does.
const int kRemoteCardBytes = 450000;

/// The most cards no longer published that are kept on the phone, so what a
/// reader kept of them still opens.
const int kRemoteCardsKept = 200;

abstract final class RemoteCards {
  static const String _kReady = 'knowit.remoteCards.ready';
  static const String _kKept = 'knowit.remoteCards.kept';

  static SharedPreferences? _prefs;

  /// The pages on the phone, by name, each as its name promises.
  static Set<String> _ready = {};

  /// Every card the server published, as it published it, by id: the ones
  /// it no longer does are the layer's [CardLayer.kept].
  static Map<String, Map<String, Object?>> _kept = {};

  static RemoteConfig? _from;
  static int _readyRevision = 0;
  static int _builtRevision = -1;
  static CardLayer _layer = CardLayer.empty;
  static bool _building = false;
  static final Set<String> _coming = {};

  /// Whether the pages of the cards are fetched ahead, so each is on the
  /// phone before it is shown. Tests turn it off.
  static bool fetchPages = true;

  /// Moves on when a page arrives and a card takes its place: whatever
  /// shows cards may listen and redraw.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// Lays the server's cards over the bank, from the document in use and
  /// what the phone kept of them. Called at start, after Remote.restore, and
  /// before a card is dealt; cheap when nothing is stored.
  static void restore(SharedPreferences prefs) {
    _prefs = prefs;
    _ready = {...?prefs.getStringList(_kReady)};
    _kept = {};
    final String? kept = prefs.getString(_kKept);
    if (kept != null) {
      try {
        final Object? raw = jsonDecode(kept);
        if (raw is Map) {
          for (final MapEntry<Object?, Object?> e in raw.entries) {
            if (e.value is Map) {
              _kept['${e.key}'] = Map<String, Object?>.from(e.value! as Map);
            }
          }
        }
      } catch (_) {
        prefs.remove(_kKept);
      }
    }
    install();
  }

  /// Makes the bank read its layer from here.
  static void install() {
    _from = null;
    PillBank.layerSource = layer;
  }

  /// Back to nothing laid over the bank. Tests, and nothing else.
  @visibleForTesting
  static void reset() {
    _prefs = null;
    _ready = {};
    _kept = {};
    _from = null;
    _layer = CardLayer.empty;
    _builtRevision = -1;
    _coming.clear();
    fetchPages = true;
    PillBank.layerSource = () => CardLayer.empty;
  }

  /// The pages known to be on the phone. Tests, and nothing else.
  @visibleForTesting
  static Set<String> get ready => _ready;

  /// The layer for the document in use: built again only when the document
  /// or the pages on the phone changed.
  static CardLayer layer() {
    final RemoteConfig config = Remote.config;
    if (_building ||
        (identical(config, _from) && _builtRevision == _readyRevision)) {
      return _layer;
    }
    _building = true;
    try {
      _from = config;
      _builtRevision = _readyRevision;
      _layer = _build(config['cards']);
    } catch (error) {
      // Whatever the server said, the bank stands as the build has it.
      debugPrint('Astute: the remote cards were passed over: $error');
      _layer = CardLayer.empty;
    } finally {
      _building = false;
    }
    return _layer;
  }

  static CardLayer _build(Object? part) {
    final Map<String, Pill> added = {};
    final Map<String, Pill> replaced = {};
    final Set<String> dealt = {};
    final List<String> wanted = [];
    bool keptChanged = false;
    final Object? entries = part is Map ? part['cards'] : null;
    if (entries is List) {
      for (final Object? raw in entries.take(kRemoteCardsMost)) {
        final (Pill card, Map<String, Object?> json, bool override)? read =
            _read(raw);
        if (read == null) continue;
        final (Pill card, Map<String, Object?> json, bool override) = read;
        if (added.containsKey(card.id) || replaced.containsKey(card.id)) {
          continue;
        }
        final String page = card.web!.page!;
        if (!_ready.contains(page)) wanted.add(page);
        if (override) {
          if (_ready.contains(page)) replaced[card.id] = card;
          continue;
        }
        added[card.id] = card;
        if (json['deal'] == true && !card.isAboutAPlace) dealt.add(card.id);
        final Map<String, Object?> keep = {...json}..remove('deal');
        if (!_sameJson(_kept[card.id], keep)) {
          _kept.remove(card.id);
          _kept[card.id] = keep;
          keptChanged = true;
        }
      }
    }
    while (_kept.length > kRemoteCardsKept) {
      _kept.remove(_kept.keys.first);
      keptChanged = true;
    }
    final Map<String, Pill> kept = {};
    for (final MapEntry<String, Map<String, Object?>> e in _kept.entries) {
      if (added.containsKey(e.key) || PillBank.ownCard(e.key) != null) {
        continue;
      }
      try {
        kept[e.key] = cardFromJson(e.value);
      } on FormatException {
        // A card this build can no longer read stays unread.
      }
    }
    if (keptChanged) _saveKept();
    // Pages no card names any more are forgotten.
    final Set<String> named = {
      for (final Pill p in [...added.values, ...replaced.values]) p.web!.page!,
      ...wanted,
    };
    if (_ready.any((r) => !named.contains(r))) {
      _ready = _ready.intersection(named);
      _saveReady();
    }
    if (fetchPages && wanted.isNotEmpty) {
      scheduleMicrotask(() => _fetch(wanted));
    }
    if (added.isEmpty && replaced.isEmpty && kept.isEmpty) {
      return CardLayer.empty;
    }
    return CardLayer(
      added: added,
      replaced: replaced,
      kept: kept,
      dealt: dealt,
    );
  }

  static bool _sameJson(Object? a, Object? b) => jsonEncode(a) == jsonEncode(b);

  /// One card of the part, read as the bank reads its own, or null when this
  /// build should pass it over.
  static (Pill, Map<String, Object?>, bool)? _read(Object? raw) {
    if (raw is! Map) return null;
    final Map<String, Object?> json = Map<String, Object?>.from(raw);
    final Object? id = json['id'];
    final Object? web = json['web'];
    if (id is! String || web is! Map) return null;
    final Object? page = web['page'];
    if (page is! String || !page.startsWith('remote/')) return null;
    final Object? bytes = web['bytes'];
    if (bytes is int && bytes > kRemoteCardBytes) return null;
    final bool override = json['override'] == true;
    final Pill? own = PillBank.ownCard(id);
    if (own != null) {
      // A card of the bank is replaced only when the server says so.
      if (!override || PillBank.ownRetired(id)) return null;
      final WebFace? face = own.web;
      if (face != null && !face.remote && face.showable) {
        json['web'] = {
          ...Map<String, Object?>.from(web),
          'fallback': webToJson(face, challenge: own.challenge),
        };
      }
    } else if (override) {
      return null;
    }
    final Pill card;
    try {
      card = cardFromJson(json);
    } on FormatException {
      return null;
    }
    if (card.needsLaterKit || card.web?.page == null) return null;
    return (card, json, override);
  }

  /// Fetches [pages] onto the phone, each as its name promises; a card in
  /// place of one of the bank's takes it the moment its page is here.
  static Future<void> _fetch(List<String> pages) async {
    for (final String page in pages) {
      if (_ready.contains(page) || !_coming.add(page)) continue;
      unawaited(
        CardPages.instance
            .html(WebFace(page: page))
            .then<void>((String html) {
              if (!CardPages.matches(page, html)) return;
              _ready.add(page);
              _saveReady();
              _readyRevision++;
              revision.value++;
            }, onError: (Object _) {})
            .whenComplete(() => _coming.remove(page)),
      );
    }
  }

  static void _saveReady() =>
      _prefs?.setStringList(_kReady, _ready.toList()).ignore();

  static void _saveKept() =>
      _prefs?.setString(_kKept, jsonEncode(_kept)).ignore();
}
