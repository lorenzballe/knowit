/// The reader's side of the layer that sharpens (lib/models/book_sharpen.dart),
/// kept between starts: the answer picked after each part, when the book was
/// finished, the week's exercise taken on and done, which reviews have come
/// back and been answered, and the line taken away.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/book_sharpen.dart';
import 'book_sharpen_content.dart';

/// One book's record.
class SharpenRecord {
  const SharpenRecord({
    this.answers = const {},
    this.finishedAt,
    this.exerciseAt,
    this.exerciseDone = false,
    this.reviewed = const {},
    this.takeaway,
    this.takeawayAt,
  });

  /// The option picked after each part, by part.
  final Map<int, int> answers;
  final DateTime? finishedAt;
  final DateTime? exerciseAt;
  final bool exerciseDone;

  /// The reviews answered, by their index in [kReviewAfter].
  final Set<int> reviewed;
  final String? takeaway;
  final DateTime? takeawayAt;

  SharpenRecord copyWith({
    Map<int, int>? answers,
    DateTime? finishedAt,
    DateTime? exerciseAt,
    bool? exerciseDone,
    Set<int>? reviewed,
    String? takeaway,
    DateTime? takeawayAt,
  }) => SharpenRecord(
    answers: answers ?? this.answers,
    finishedAt: finishedAt ?? this.finishedAt,
    exerciseAt: exerciseAt ?? this.exerciseAt,
    exerciseDone: exerciseDone ?? this.exerciseDone,
    reviewed: reviewed ?? this.reviewed,
    takeaway: takeaway ?? this.takeaway,
    takeawayAt: takeawayAt ?? this.takeawayAt,
  );

  Map<String, Object?> toJson() => {
    if (answers.isNotEmpty)
      'answers': {for (final e in answers.entries) '${e.key}': e.value},
    if (finishedAt != null) 'finished': finishedAt!.toIso8601String(),
    if (exerciseAt != null) 'exercise': exerciseAt!.toIso8601String(),
    if (exerciseDone) 'exerciseDone': true,
    if (reviewed.isNotEmpty) 'reviewed': reviewed.toList()..sort(),
    if (takeaway != null) 'takeaway': takeaway,
    if (takeawayAt != null) 'takeawayAt': takeawayAt!.toIso8601String(),
  };

  static SharpenRecord fromJson(Object? raw) {
    if (raw is! Map) return const SharpenRecord();
    DateTime? at(Object? v) => v is String ? DateTime.tryParse(v) : null;
    final Object? a = raw['answers'], r = raw['reviewed'], t = raw['takeaway'];
    return SharpenRecord(
      answers: {
        if (a is Map)
          for (final e in a.entries)
            if (int.tryParse('${e.key}') != null && e.value is int)
              int.parse('${e.key}'): e.value as int,
      },
      finishedAt: at(raw['finished']),
      exerciseAt: at(raw['exercise']),
      exerciseDone: raw['exerciseDone'] == true,
      reviewed: {
        if (r is List)
          for (final Object? i in r)
            if (i is int) i,
      },
      takeaway: t is String && t.trim().isNotEmpty ? t : null,
      takeawayAt: at(raw['takeawayAt']),
    );
  }
}

/// A review that has come back: the book, which one, and the question.
class DueReview {
  const DueReview(this.book, this.index, this.question);

  final String book;
  final int index;
  final SharpenQuestion question;
}

/// A line taken away, with its book, for the profile.
class Takeaway {
  const Takeaway(this.book, this.line, this.at);

  final String book;
  final String line;
  final DateTime? at;
}

/// Every book's record, kept on the phone.
class SharpenShelf extends ChangeNotifier {
  static const String _key = 'knowit.sharpen';

  SharedPreferences? _prefs;
  Map<String, SharpenRecord> _records = {};

  SharpenRecord of(String book) => _records[book] ?? const SharpenRecord();

  void restore(SharedPreferences prefs) {
    _prefs = prefs;
    _records = {};
    try {
      final String? raw = prefs.getString(_key);
      final Object? doc = raw == null ? null : jsonDecode(raw);
      if (doc is Map) {
        for (final e in doc.entries) {
          if (e.key is String) {
            _records[e.key as String] = SharpenRecord.fromJson(e.value);
          }
        }
      }
    } catch (_) {
      _records = {};
    }
  }

  void forget() {
    _records = {};
    _prefs?.remove(_key);
    notifyListeners();
  }

  Future<void> _put(String book, SharpenRecord r) async {
    _records[book] = r;
    notifyListeners();
    await _prefs?.setString(
      _key,
      jsonEncode({for (final e in _records.entries) e.key: e.value.toJson()}),
    );
  }

  /// The option picked after part [part], one [of] so many; the first pick
  /// stands, unless the question has since lost the answer it names.
  Future<void> answer(String book, int part, int option, {int? of}) {
    final SharpenRecord r = this.of(book);
    final int? was = r.answers[part];
    if (was != null && (of == null || was < of)) return Future.value();
    return _put(book, r.copyWith(answers: {...r.answers, part: option}));
  }

  /// The book read to its end; the first time is the one the reviews count
  /// from.
  Future<void> finish(String book, DateTime now) {
    final SharpenRecord r = of(book);
    if (r.finishedAt != null) return Future.value();
    return _put(book, r.copyWith(finishedAt: now));
  }

  Future<void> takeExercise(String book, DateTime now) =>
      _put(book, of(book).copyWith(exerciseAt: now));

  Future<void> exerciseDone(String book) =>
      _put(book, of(book).copyWith(exerciseDone: true));

  Future<void> review(String book, int index) {
    final SharpenRecord r = of(book);
    return _put(book, r.copyWith(reviewed: {...r.reviewed, index}));
  }

  Future<void> keepTakeaway(String book, String line, DateTime now) {
    final String t = line.trim();
    if (t.isEmpty) return Future.value();
    return _put(book, of(book).copyWith(takeaway: t, takeawayAt: now));
  }

  /// The reviews due at [now], the oldest first: one a book at most, the
  /// earliest not yet answered.
  List<DueReview> due(DateTime now) {
    final List<(DateTime, DueReview)> out = [];
    for (final e in _records.entries) {
      final DateTime? done = e.value.finishedAt;
      final BookSharpen? s = sharpenOf(e.key);
      if (done == null || s == null) continue;
      for (int i = 0; i < kReviewAfter.length && i < s.reviews.length; i++) {
        if (e.value.reviewed.contains(i)) continue;
        final DateTime when = done.add(kReviewAfter[i]);
        if (!now.isBefore(when))
          out.add((when, DueReview(e.key, i, s.reviews[i])));
        break;
      }
    }
    out.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final x in out) x.$2];
  }

  /// The lines taken away, the newest first.
  List<Takeaway> get takeaways => [
    for (final e in _records.entries)
      if (e.value.takeaway != null)
        Takeaway(e.key, e.value.takeaway!, e.value.takeawayAt),
  ]..sort((a, b) => (b.at ?? DateTime(0)).compareTo(a.at ?? DateTime(0)));
}
