import '../../../state/app_state.dart';

/// What each shelf showed today, per reader's state, so a shelf drawn again
/// in the same day shows the same cards in the same places.
final Expando<Map<String, Object>> _held = Expando('held shelves');

/// The cards a shelf keyed [key] shows today: [pick] the first time it is
/// asked for on a day, the same answer after that, so a card read and
/// returned from stays where it was (marked read) rather than leaving the
/// row. A new day picks afresh. An empty pick (nothing to show) is not
/// held, so a shelf still fills once its cards come.
T held<T extends Object>(AppState app, String key, T? Function() pick) =>
    heldOrNull(app, key, pick) as T;

/// [held], for a pick that may find nothing: null is passed on, not held.
T? heldOrNull<T extends Object>(
  AppState app,
  String key,
  T? Function() pick, {
  bool Function(T)? empty,
}) {
  final DateTime d = app.today;
  final String k = '$key|${d.year}-${d.month}-${d.day}';
  final Map<String, Object> map = _held[app] ??= {};
  final Object? kept = map[k];
  if (kept is T) return kept;
  final T? fresh = pick();
  if (fresh != null &&
      !(fresh is List && fresh.isEmpty) &&
      !(empty?.call(fresh) ?? false)) {
    map[k] = fresh;
  }
  return fresh;
}
