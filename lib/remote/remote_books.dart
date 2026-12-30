/// Books from the server: the `books` part of the remote document
/// (`remote/books/<id>/` in the repository, checked by
/// tool/remote/parts/books.py), with their files beside the cards on the
/// site (`https://astutetheapp.com/cards/remote/books/…?v=<hash>`).
///
///     {"books": [
///       {"id": "rich-dad-poor-dad", "override": true,
///        "cover": {"file": "remote/books/rich-dad-poor-dad-cover.jpg?v=…",
///                  "bytes": 52773, "width": 600, "height": 900, "source": "…"}},
///       {"id": "on-the-origin-of-species", "title": "…", "titles": {"it": "…"},
///        "author": "…", "year": 1859, "subject": "nature", "areas": ["news"],
///        "position": 2, "cover": {…}, "summary": {"file": "…", "parts": 6, …},
///        "audio": [{"file": "remote/books/audio/…-1.mp3?v=…"}, …],
///        "cards": [{…the bank's own card, its `book` written in…}, …]}]}
///
/// Two kinds of entry:
///
/// * **A book of the bank** (`"override": true`) keeps its cards and its
///   summary, and takes from the server whatever the entry says: a cover,
///   its title by language, author's line and badge, its areas, its place
///   on the shelf, or that it is hidden; and what it asks of its reader
///   (`sharpen`: the question after each part, the two that come back, one
///   thing to do this week, the lines to take away).
/// * **A new book** brings everything: its cards, read by the bank's own
///   reader and laid over the bank with the server's cards
///   (lib/remote/remote_cards.dart), its cover, its summary and, if the
///   server has them, its parts read aloud. It is shown, everywhere a book
///   is, only once it is whole on the phone: its cover and its summary
///   fetched and checked by their hash. A book half downloaded, or with a
///   card this build cannot read, is not shown at all.
///
/// A cover is shown, in order of what is at hand: the server's, once on the
/// phone; the one the build carries (assets/books/, the same file while the
/// document is the one the build shipped with); the site's cover of a book
/// of the bank (web/cards/covers/); the cover the app draws. Every file is
/// kept on the phone once fetched, in the app's own folder, so a book stays
/// whole offline.
///
/// The parts read aloud are played from the phone once kept and from the
/// site until then, and kept as they are first heard. A new book without
/// recordings is heard only where the server can read its summary; on a
/// server that cannot, it is read, not heard.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../data/book_sharpen_content.dart' show kBookSharpen, sharpenElsewhere;
import '../data/book_summaries.dart';
import '../data/books.dart';
import '../data/card_json.dart';
import '../data/card_layer.dart';
import '../data/card_pages.dart' show kCardsBase;
import '../data/goals.dart';
import '../data/pill_bank.dart';
import '../models/book_sharpen.dart';
import '../models/book_summary.dart';
import '../models/pill.dart';
import '../sync/book_audio_client.dart';
import '../widgets/web/thumb_store.dart';
import 'remote.dart';
import 'remote_cards.dart';

/// The most books the part may publish at once; the rest are passed over.
const int kRemoteBooksMost = 80;

/// What one file may weigh, as the document says it does: a cover, a
/// summary, a part read aloud.
const int kRemoteCoverBytes = 400000;
const int kRemoteSummaryBytes = 200000;
const int kRemoteAudioBytes = 8000000;

/// The most cards of books no longer published kept on the phone, so what a
/// reader kept of them still opens.
const int kRemoteBookCardsKept = 200;

/// A file the document names: under `remote/books/`, with the hash of its
/// bytes, which the phone checks before it keeps it.
@immutable
class RemoteBookFile {
  const RemoteBookFile(this.file, this.bytes);

  /// The name the document gives it, `remote/books/…?v=<hash>`.
  final String file;

  /// What it weighs, as the document says.
  final int bytes;

  /// The hash of its bytes, as its name promises.
  String get hash => Uri.parse(file).queryParameters['v'] ?? '';

  /// Where the site serves it.
  Uri get url => Uri.parse(kCardsBase).resolve(file);

  /// Its extension: jpg, png, webp, json, mp3.
  String get extension {
    final String path = Uri.parse(file).path;
    final int dot = path.lastIndexOf('.');
    return dot < 0 ? '' : path.substring(dot + 1);
  }

  /// Whether [data] is the file its name promises.
  bool matches(List<int> data) =>
      hash.isNotEmpty && sha256.convert(data).toString().startsWith(hash);

  /// One file of the part, or null when this build should pass it over: a
  /// name outside `remote/books/`, with no hash, or heavier than [most].
  static RemoteBookFile? read(Object? raw, int most) {
    if (raw is! Map) return null;
    final Object? file = raw['file'], bytes = raw['bytes'];
    if (file is! String || !file.startsWith('remote/books/')) return null;
    if (bytes is! int || bytes <= 0 || bytes > most) return null;
    final RemoteBookFile f = RemoteBookFile(file, bytes);
    return f.hash.length >= 8 ? f : null;
  }

  @override
  bool operator ==(Object other) =>
      other is RemoteBookFile && other.file == file;

  @override
  int get hashCode => file.hashCode;
}

/// One book of the part, as this build reads it.
@immutable
class RemoteBook {
  const RemoteBook({
    required this.id,
    required this.override,
    this.hidden = false,
    this.title,
    this.titles = const {},
    this.author,
    this.badge,
    this.areas,
    this.position,
    this.cover,
    this.summary,
    this.minutes = 0,
    this.parts = 0,
    this.words = 0,
    this.audio = const [],
    this.cards = const [],
    this.cardJson = const [],
    this.sharpen,
  });

  final String id;

  /// A book of the bank, changed; false for a book the server added.
  final bool override;
  final bool hidden;
  final String? title;
  final Map<String, String> titles;
  final String? author;
  final String? badge;
  final List<Goal>? areas;
  final int? position;
  final RemoteBookFile? cover;
  final RemoteBookFile? summary;
  final int minutes, parts, words;

  /// Its summary read aloud, a file a part.
  final List<RemoteBookFile> audio;

  /// A new book's cards, part 1 first, and as the document wrote them.
  final List<Pill> cards;
  final List<Map<String, Object?>> cardJson;

  /// What it asks of its reader, over the build's own; null as built.
  final BookSharpen? sharpen;

  /// The title in [language], or the one the book has.
  String? titleIn(String language) => titles[language] ?? title;
}

/// The part as the phone can show it now.
@immutable
class _Shelf {
  const _Shelf({
    this.books = const {},
    this.shown = const {},
    this.edits = BookEdits.none,
    this.added = const {},
    this.kept = const {},
  });

  /// Every book the part publishes for this reader, by id.
  final Map<String, RemoteBook> books;

  /// The new books that are whole on the phone, by id.
  final Map<String, RemoteBook> shown;
  final BookEdits edits;

  /// Their cards, and the cards of books no longer published, by id.
  final Map<String, Pill> added;
  final Map<String, Pill> kept;
}

abstract final class RemoteBooks {
  static const String _kReady = 'knowit.remoteBooks.ready';
  static const String _kKept = 'knowit.remoteBooks.kept';

  static SharedPreferences? _prefs;

  /// The files on the phone, by name, each checked against its name.
  static Set<String> _ready = {};

  /// The cards of every new book once shown, by id, as published.
  static Map<String, Map<String, Object?>> _kept = {};

  /// The summaries' texts in memory, by name.
  static final Map<String, String> _texts = {};

  static final Set<String> _coming = {};
  static final Map<String, DateTime> _failedAt = {};
  static int _readyRevision = 0;
  static String? _builtFor;
  static _Shelf _shelf = const _Shelf();
  static CardLayer? _mergedFrom;
  static _Shelf? _mergedShelf;
  static CardLayer _merged = CardLayer.empty;

  /// Where the files are kept. Tests keep them in memory.
  static ThumbStore store = remoteBookStoreOnThisPhone();

  /// How a file is fetched. Tests never touch the network.
  static Future<Uint8List> Function(Uri url) download = _download;

  /// Where the files the build carries are read from.
  static AssetBundle assets = rootBundle;

  /// Whether the files are fetched ahead, so a book is whole before it is
  /// shown. Tests may turn it off.
  static bool fetchFiles = true;

  /// Who is looking, for an audience and a title's language. Set by the
  /// app at start; a test may set it.
  static RemoteContext Function()? who;

  /// Moves on when a file arrives and what the books show changes:
  /// whatever shows a cover may listen and redraw.
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);

  /// Lays the server's books over the bank, from the document in use and
  /// what the phone kept. Called at start, after RemoteCards.restore.
  static void restore(
    SharedPreferences prefs, {
    RemoteContext Function()? who,
  }) {
    _prefs = prefs;
    if (who != null) RemoteBooks.who = who;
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
    unawaited(_readTexts());
  }

  /// Makes the bank, the shelves, the summaries and the player read the
  /// server's books from here.
  static void install() {
    _builtFor = null;
    PillBank.layerSource = layer;
    bookEdits = edits;
    PillBank.remoteSummary = summaryOf;
    sharpenElsewhere = (id) => _current().books[id]?.sharpen;
    BookSummaries.heldElsewhere = (file) => _texts[file];
    BookSummaries.readElsewhere = _textOf;
    BookAudioClient.recorded = _recorded;
  }

  /// Back to nothing from the server. Tests, and nothing else.
  @visibleForTesting
  static void reset() {
    _prefs = null;
    _ready = {};
    _kept = {};
    _texts.clear();
    _coming.clear();
    _failedAt.clear();
    _builtFor = null;
    _shelf = const _Shelf();
    _mergedFrom = null;
    _mergedShelf = null;
    _merged = CardLayer.empty;
    store = MemoryThumbStore();
    download = _download;
    assets = rootBundle;
    fetchFiles = true;
    who = null;
    bookEdits = () => BookEdits.none;
    PillBank.remoteSummary = (_) => null;
    sharpenElsewhere = (_) => null;
    BookSummaries.heldElsewhere = (_) => null;
    BookSummaries.readElsewhere = (_) async => null;
    BookAudioClient.recorded = (_, _) async => null;
  }

  /// The files known to be on the phone. Tests, and nothing else.
  @visibleForTesting
  static Set<String> get ready => _ready;

  // ------------------------------------------------------------------
  // What the shelves read

  /// The version of the site's covers of the bank's books
  /// (web/cards/covers/, `books.coversVersion` in the document, which the
  /// bundler writes from web/cards/covers/SOURCES.json), or null when the
  /// document in use has none. The app asks for each cover under it
  /// (bookCoverUrl), so a cover changed on the site reaches every phone
  /// with the next document, without a release, even one that kept the old
  /// cover.
  static String? get coversVersion {
    final Object? part = Remote.config['books'];
    final Object? v = part is Map ? part['coversVersion'] : null;
    return v is String && RegExp(r'^[0-9a-f]{12}$').hasMatch(v) ? v : null;
  }

  /// The server's changes to the books, for [booksOf].
  static BookEdits edits() => _current().edits;

  /// The bank's layer with the cards of the new books laid on it, beside
  /// the server's own cards.
  static CardLayer layer() {
    final CardLayer cards = RemoteCards.layer();
    final _Shelf shelf = _current();
    if (identical(cards, _mergedFrom) && identical(shelf, _mergedShelf)) {
      return _merged;
    }
    _mergedFrom = cards;
    _mergedShelf = shelf;
    if (shelf.added.isEmpty && shelf.kept.isEmpty) return _merged = cards;
    return _merged = CardLayer(
      added: {...cards.added, ...shelf.added},
      replaced: cards.replaced,
      kept: {
        ...cards.kept,
        for (final MapEntry<String, Pill> e in shelf.kept.entries)
          if (!cards.added.containsKey(e.key)) e.key: e.value,
      },
      dealt: cards.dealt,
    );
  }

  /// The book [id] as the server publishes it for this reader, if it does.
  static RemoteBook? bookOf(String id) => _current().books[id];

  /// The books the server chose for the skill [key]
  /// (`remote/books/skills.json`), the one to start with first; null when
  /// the document says nothing of it, and the build's own choice stands.
  static List<String>? forSkill(String key) {
    try {
      final Object? part = Remote.config['books'];
      final Object? skills = part is Map ? part['skills'] : null;
      final Object? ids = skills is Map ? skills[key] : null;
      if (ids is! List || ids.isEmpty) return null;
      return [
        for (final Object? id in ids.take(8))
          if (id is String && id.isNotEmpty) id,
      ];
    } catch (_) {
      return null;
    }
  }

  /// The summary of a new book, once it is on the phone.
  static SummaryRef? summaryOf(String id) {
    final RemoteBook? book = _current().shown[id];
    final RemoteBookFile? s = book?.summary;
    if (book == null || s == null) return null;
    return SummaryRef(
      file: s.file,
      minutes: book.minutes,
      parts: book.parts,
      words: book.words,
    );
  }

  /// Whether [id] is a new book with its own recordings: heard from them,
  /// not from the server's voice.
  static bool hasRecording(String id) =>
      _current().shown[id]?.audio.isNotEmpty ?? false;

  /// Whether [id] is a book the server added (and the phone shows): the
  /// server's voice reads only the bank's books, so such a book is heard
  /// only from its own recordings.
  static bool isAdded(String id) => _current().shown.containsKey(id);

  /// The server's cover of [id], at hand now: the one kept on the phone,
  /// or the one the build carries. Null when there is none yet, and the
  /// cover the book has without the server is shown meanwhile; a cover not
  /// yet on the phone is fetched.
  static ImageProvider? coverOf(String id) {
    final RemoteBook? book = _current().books[id];
    final RemoteBookFile? cover = book?.cover;
    if (book == null || cover == null) return null;
    if (_built(id, cover)) return AssetImage(_assetOf(id, cover));
    if (_ready.contains(cover.file)) return _KeptCover(cover);
    _want(cover);
    // Meanwhile, the cover the build carries, if it carries one.
    final RemoteBookFile? older = _builtCover(id);
    return older == null ? null : AssetImage(_assetOf(id, older));
  }

  /// The bytes of the server's cover of [id] kept on the phone, for what the
  /// app does not draw itself (a page of ours, page_answers.dart); null where
  /// the cover is the build's or the site's, or not here yet.
  static Future<Uint8List?> coverBytes(String id) async {
    final RemoteBookFile? cover = _current().books[id]?.cover;
    if (cover == null || !_ready.contains(cover.file)) return null;
    final Uint8List? bytes = await store.read(cover.file);
    return bytes != null && cover.matches(bytes) ? bytes : null;
  }

  // ------------------------------------------------------------------
  // Reading the part

  static RemoteContext _who() =>
      who?.call() ??
      RemoteContext(
        platform: Remote.platform,
        build: Remote.build,
        language: 'en',
        plus: false,
        daysSinceInstall: 0,
        now: DateTime.now(),
      );

  static _Shelf _current() {
    final RemoteConfig config = Remote.config;
    final RemoteContext at = _who();
    final String key =
        '${identityHashCode(config)}|$_readyRevision|${at.language}|'
        '${at.plus}|${at.build}|${at.daysSinceInstall}|'
        '${at.now.year}-${at.now.month}-${at.now.day}-${at.now.hour}';
    if (key == _builtFor) return _shelf;
    _builtFor = key;
    try {
      _shelf = _build(config['books'], at);
    } catch (error) {
      // Whatever the server said, the books stand as the build has them.
      debugPrint('Astute: the remote books were passed over: $error');
      _shelf = const _Shelf();
    }
    return _shelf;
  }

  static _Shelf _build(Object? part, RemoteContext at) {
    final Object? entries = part is Map ? part['books'] : null;
    final Map<String, RemoteBook> books = {};
    final Map<String, RemoteBook> shown = {};
    final Set<String> hidden = {}, added = {};
    final Map<String, int> positions = {};
    final Map<String, String> titles = {}, authors = {}, badges = {};
    final Map<String, List<Goal>> areas = {};
    final Map<String, Pill> cards = {};
    final List<RemoteBookFile> wanted = [];
    bool keptChanged = false;
    if (entries is List) {
      for (final Object? raw in entries.take(kRemoteBooksMost)) {
        if (raw is! Map) continue;
        final String id = '${raw['id']}';
        if (books.containsKey(id)) continue;
        if (!Audience.allows(raw['audience'], at, salt: 'books.$id')) continue;
        final RemoteBook? book = _read(raw);
        if (book == null) continue;
        books[id] = book;
        if (book.hidden) {
          hidden.add(id);
          continue;
        }
        if (!book.override) {
          // Shown only once whole: its cover and summary on the phone.
          final List<RemoteBookFile> files = [?book.cover, ?book.summary];
          final List<RemoteBookFile> missing = [
            for (final RemoteBookFile f in files)
              if (!_built(id, f) && !_ready.contains(f.file)) f,
          ];
          wanted.addAll(missing);
          if (missing.isNotEmpty) {
            books.remove(id);
            continue;
          }
          shown[id] = book;
          added.add(id);
          for (final (int i, Pill p) in book.cards.indexed) {
            cards[p.id] = p;
            if (jsonEncode(_kept[p.id]) != jsonEncode(book.cardJson[i])) {
              _kept.remove(p.id);
              _kept[p.id] = book.cardJson[i];
              keptChanged = true;
            }
          }
        } else if (book.cover != null &&
            !_built(id, book.cover!) &&
            !_ready.contains(book.cover!.file)) {
          wanted.add(book.cover!);
        }
        final String? title = book.titleIn(at.language);
        if (title != null) titles[id] = title;
        if (book.author != null) authors[id] = book.author!;
        if (book.badge != null) badges[id] = book.badge!;
        if (book.areas != null) areas[id] = book.areas!;
        if (book.position != null) positions[id] = book.position!;
      }
    }
    while (_kept.length > kRemoteBookCardsKept) {
      _kept.remove(_kept.keys.first);
      keptChanged = true;
    }
    if (keptChanged) _saveKept();
    final Map<String, Pill> kept = {};
    for (final MapEntry<String, Map<String, Object?>> e in _kept.entries) {
      if (cards.containsKey(e.key) || PillBank.ownCard(e.key) != null) continue;
      try {
        kept[e.key] = cardFromJson(e.value);
      } on FormatException {
        // A card this build can no longer read stays unread.
      }
    }
    if (fetchFiles && wanted.isNotEmpty) {
      scheduleMicrotask(() => wanted.forEach(_want));
    }
    return _Shelf(
      books: books,
      shown: shown,
      added: cards,
      kept: kept,
      edits: BookEdits(
        hidden: hidden,
        added: added,
        positions: positions,
        titles: titles,
        authors: authors,
        badges: badges,
        areas: areas,
      ),
    );
  }

  /// One book of the part, or null when this build should pass it over.
  static RemoteBook? _read(Map<Object?, Object?> raw) {
    final Object? id = raw['id'];
    if (id is! String || id.isEmpty) return null;
    final bool override = raw['override'] == true;
    final bool known = _bankHas(id);
    // A book of the bank is changed only when the server says so; a new
    // one never takes a bank book's name.
    if (override != known) return null;
    String? text(String key, int most) {
      final Object? v = raw[key];
      return v is String && v.trim().isNotEmpty && v.length <= most ? v : null;
    }

    final Map<String, String> titles = {};
    final Object? t = raw['titles'];
    if (t is Map) {
      for (final MapEntry<Object?, Object?> e in t.entries) {
        if (e.value is String && (e.value! as String).trim().isNotEmpty) {
          titles['${e.key}'] = e.value! as String;
        }
      }
    }
    List<Goal>? areas;
    final Object? a = raw['areas'];
    if (a is List) areas = [for (final Object? k in a) ?Goal.of('$k')];
    final Object? pos = raw['position'];
    final Object? coverRaw = raw['cover'];
    final RemoteBookFile? cover = RemoteBookFile.read(
      coverRaw,
      kRemoteCoverBytes,
    );
    if (cover != null &&
        !const {'jpg', 'png', 'webp'}.contains(cover.extension)) {
      return null;
    }
    final RemoteBook base = RemoteBook(
      id: id,
      override: override,
      hidden: raw['hidden'] == true,
      title: text('title', 80),
      titles: titles,
      author: text('author', 80),
      badge: text('badge', 70),
      areas: areas,
      position: pos is int && pos >= 1 ? pos : null,
      cover: cover,
      sharpen: BookSharpen.read(
        id,
        raw['sharpen'],
        built: raw['sharpen'] == null ? null : kBookSharpen[id],
      ),
    );
    if (override) return base;

    // A new book: everything it needs, or nothing of it.
    if (base.title == null || base.author == null || cover == null) {
      return null;
    }
    final Object? s = raw['summary'];
    final RemoteBookFile? summary = RemoteBookFile.read(s, kRemoteSummaryBytes);
    int whole(String key) => s is Map && s[key] is int ? s[key]! as int : 0;
    if (s != null && (summary == null || whole('parts') < 1)) return null;
    final List<RemoteBookFile> audio = [];
    final Object? clips = raw['audio'];
    if (clips is List) {
      for (final Object? c in clips) {
        final RemoteBookFile? f = RemoteBookFile.read(c, kRemoteAudioBytes);
        if (f == null) return null;
        audio.add(f);
      }
      if (summary == null || audio.length != whole('parts')) return null;
    }
    final Object? list = raw['cards'];
    if (list is! List || list.length < 4 || list.length > 8) return null;
    final List<Pill> cards = [];
    final List<Map<String, Object?>> json = [];
    for (final Object? c in list) {
      if (c is! Map) return null;
      final Map<String, Object?> card = Map<String, Object?>.from(c);
      final Pill pill;
      try {
        pill = cardFromJson(card);
      } on FormatException {
        return null;
      }
      if (pill.book?.id != id || PillBank.ownCard(pill.id) != null) return null;
      cards.add(pill);
      json.add(card);
    }
    return RemoteBook(
      id: id,
      override: false,
      hidden: base.hidden,
      title: base.title,
      titles: titles,
      author: base.author,
      badge: base.badge,
      areas: areas,
      position: base.position,
      cover: cover,
      summary: summary,
      minutes: whole('minutes').clamp(1, 600),
      parts: whole('parts'),
      words: whole('words'),
      audio: audio,
      cards: cards,
      cardJson: json,
      sharpen: base.sharpen,
    );
  }

  static bool _bankHas(String id) => PillBank.ownBook(id);

  // ------------------------------------------------------------------
  // The build's own copies

  /// Whether the build carries [f] for [id]: the document it shipped with
  /// names the same file, which the bundler copied into assets/books/.
  static bool _built(String id, RemoteBookFile f) {
    final Object? part = Remote.embedded['books'];
    if (part is! Map || part['books'] is! List) return false;
    for (final Object? b in part['books'] as List) {
      if (b is Map && b['id'] == id) {
        for (final String key in const ['cover', 'summary']) {
          final Object? v = b[key];
          if (v is Map && v['file'] == f.file) return true;
        }
      }
    }
    return false;
  }

  /// The cover the build carries for [id], whatever the document says now.
  static RemoteBookFile? _builtCover(String id) {
    final Object? part = Remote.embedded['books'];
    if (part is! Map || part['books'] is! List) return null;
    for (final Object? b in part['books'] as List) {
      if (b is Map && b['id'] == id) {
        return RemoteBookFile.read(b['cover'], kRemoteCoverBytes);
      }
    }
    return null;
  }

  static String _assetOf(String id, RemoteBookFile f) => f.extension == 'json'
      ? 'assets/books/summaries/$id.json'
      : 'assets/books/covers/$id.${f.extension}';

  static String _idOf(String file) {
    final String name = Uri.parse(file).pathSegments.last;
    final String stem = name.substring(0, name.lastIndexOf('.'));
    return stem.endsWith('-cover')
        ? stem.substring(0, stem.length - '-cover'.length)
        : stem;
  }

  // ------------------------------------------------------------------
  // Files

  static Future<Uint8List> _download(Uri url) async {
    final http.Response r = await http
        .get(url)
        .timeout(const Duration(seconds: 60));
    if (r.statusCode != 200 || r.bodyBytes.isEmpty) {
      throw StateError('${r.statusCode} for $url');
    }
    return r.bodyBytes;
  }

  /// Fetches [f] onto the phone, checked against its name, unless it is
  /// there, on its way, or failed less than a minute ago.
  static void _want(RemoteBookFile f) {
    if (_ready.contains(f.file) || _coming.contains(f.file)) return;
    final DateTime? failed = _failedAt[f.file];
    if (failed != null &&
        DateTime.now().difference(failed) < const Duration(minutes: 1)) {
      return;
    }
    _coming.add(f.file);
    unawaited(
      _fetch(f)
          .then<void>(
            (_) {},
            onError: (Object _) {
              _failedAt[f.file] = DateTime.now();
            },
          )
          .whenComplete(() => _coming.remove(f.file)),
    );
  }

  static Future<void> _fetch(RemoteBookFile f) async {
    final Uint8List data = await download(f.url);
    if (data.length != f.bytes || !f.matches(data)) {
      throw StateError('${f.file} is not the file its name promises');
    }
    await store.write(f.file, data);
    if (f.extension == 'json') _texts[f.file] = utf8.decode(data);
    _ready.add(f.file);
    _saveReady();
    _readyRevision++;
    revision.value++;
  }

  /// Reads the texts of the summaries on the phone, so a book opens at
  /// once.
  static Future<void> _readTexts() async {
    final Object? part = Remote.config['books'];
    if (part is! Map || part['books'] is! List) return;
    for (final Object? b in part['books'] as List) {
      if (b is! Map) continue;
      final RemoteBookFile? s = RemoteBookFile.read(
        b['summary'],
        kRemoteSummaryBytes,
      );
      if (s != null) await _textOf(s.file);
    }
  }

  /// The text of the summary [file], from memory, the phone or the build.
  static Future<String?> _textOf(String file) async {
    final String? held = _texts[file];
    if (held != null) return held;
    final String id = _idOf(file);
    final RemoteBookFile f = RemoteBookFile(file, 1);
    try {
      if (_built(id, f)) {
        return _texts[file] = await assets.loadString(_assetOf(id, f));
      }
      if (_ready.contains(file)) {
        final Uint8List? kept = await store.read(file);
        if (kept != null && f.matches(kept)) {
          return _texts[file] = utf8.decode(kept);
        }
        // Gone from the phone: fetched again.
        _forget(file);
      }
    } catch (_) {}
    return null;
  }

  static void _forget(String file) {
    if (_ready.remove(file)) {
      _saveReady();
      _readyRevision++;
      revision.value++;
    }
  }

  /// A part of a new book read aloud, from its recordings: the file on the
  /// phone, or the site's while it is being kept. Null: not a book with
  /// recordings, and the server is asked.
  static Future<BookAudioReply?> _recorded(String id, int part) async {
    final RemoteBook? book = _current().shown[id];
    if (book == null || book.audio.isEmpty) return null;
    if (part < 0 || part >= book.audio.length) {
      return const BookAudioNone(BookAudioWhyNot.nothing);
    }
    final RemoteBookFile f = book.audio[part];
    if (_ready.contains(f.file)) {
      try {
        final String? path = await store.pathOf(f.file);
        if (path != null) return BookAudioClip(url: Uri.file(path));
      } catch (_) {}
    }
    _want(f);
    return BookAudioClip(url: f.url);
  }

  static void _saveReady() =>
      _prefs?.setStringList(_kReady, _ready.toList()).ignore();

  static void _saveKept() =>
      _prefs?.setString(_kKept, jsonEncode(_kept)).ignore();
}

/// A cover kept on the phone, read from where it is kept; when it is gone,
/// it is fetched again and, meanwhile, fails, so the cover falls back.
@immutable
class _KeptCover extends ImageProvider<_KeptCover> {
  const _KeptCover(this.file);

  final RemoteBookFile file;

  @override
  Future<_KeptCover> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture<_KeptCover>(this);

  @override
  ImageStreamCompleter loadImage(_KeptCover key, ImageDecoderCallback decode) =>
      MultiFrameImageStreamCompleter(
        codec: _load(decode),
        scale: 1,
        debugLabel: file.file,
      );

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final Uint8List? bytes = await RemoteBooks.store.read(file.file);
    if (bytes == null || !file.matches(bytes)) {
      RemoteBooks._forget(file.file);
      throw StateError('${file.file} is no longer on the phone');
    }
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) => other is _KeptCover && other.file == file;

  @override
  int get hashCode => file.hashCode;
}
