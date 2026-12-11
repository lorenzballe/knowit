import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Which lessons the reader has finished, kept on the phone.
class CourseProgress extends ChangeNotifier {
  CourseProgress._();

  static final CourseProgress instance = CourseProgress._();

  static const String _key = 'knowit.courses.done';

  final Set<String> _done = {};
  bool _loaded = false;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      _done.addAll(prefs.getStringList(_key) ?? const []);
      notifyListeners();
    } catch (_) {}
  }

  bool isDone(String lessonId) => _done.contains(lessonId);

  int doneIn(Iterable<String> ids) => ids.where(_done.contains).length;

  Future<void> finish(String lessonId) async {
    if (!_done.add(lessonId)) return;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, _done.toList());
    } catch (_) {}
  }
}
