/// The three hours the app can come at: one list, read by the first run's
/// "When do you usually read?", by the reminder sheet, by the welcome's
/// "Tomorrow, 8:00 AM" and by the reminder a reader who answered nothing
/// has. They were written in three places, and a reader who said "evening"
/// (20:30) opened a sheet whose evening was 19:00.
library;

import '../remote/knobs.dart';

/// The times, in the order a day runs: before the first coffee, at lunch,
/// and the evening, when most days are read.
const List<String> kReminderTimes = ['08:00', '12:30', '20:30'];

/// The hour of a reader who has said none: the morning's.
const String kReminderDefault = '08:00';

/// The three, as the server may move them (`push.times`): each within the
/// part of the day its word names — the morning before eleven, lunchtime
/// before three, the evening from five to eleven — so "Morning" never
/// stands beside a time in the afternoon.
const RemoteTimes kReminderTimesKnob = RemoteTimes(
  'push.times',
  fallback: kReminderTimes,
  windows: [('05:00', '11:00'), ('11:00', '15:00'), ('17:00', '23:00')],
);

/// The times offered now: [kReminderTimes], or the server's.
List<String> reminderTimes() => kReminderTimesKnob.value;
