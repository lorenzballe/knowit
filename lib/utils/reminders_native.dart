import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../l10n/l10n.dart';
import '../models/reminder.dart';

import '../analytics.dart';
import '../measure/session.dart';

/// The daily nudge, on a phone.
///
/// A daily app that never speaks first is a daily app somebody opens twice.
/// This is the single mechanism that brings anybody back, and for the whole
/// of this project's life it was armed only from the settings switch — a
/// fresh install, with the switch already on, never scheduled anything.
///
/// Scheduling is deliberately inexact. A reminder to read five cards does not
/// need to land on the second, and asking for exact alarms means asking
/// Android for a permission it now guards closely — a trade with nothing on
/// the app's side of it.

final FlutterLocalNotificationsPlugin _plugin =
    FlutterLocalNotificationsPlugin();

bool _ready = false;

/// Whether a real daily reminder can be delivered at all here.
bool get remindersSupported => true;

Future<void> _init() async {
  if (_ready) return;
  tz.initializeTimeZones();
  // The scheduler's clock is UTC until told otherwise. Left as it was, a
  // reminder set for 08:30 arrived at 10:30 in Rome all summer — the plugin
  // did exactly what it was asked, in the wrong zone.
  try {
    final String zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone));
  } catch (_) {
    // An unknown zone name leaves UTC in place, which is late rather than
    // silent. Nothing here is worth failing the app for.
  }
  await _plugin.initialize(
    const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        // Asked for explicitly later, so the prompt lands when the reader has
        // chosen a time rather than on first launch.
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    ),
    onDidReceiveNotificationResponse: (response) =>
        _sayOpened(response.payload, launched: false),
  );
  _ready = true;
  // A reminder that opened the app from nothing arrives here instead.
  try {
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _sayOpened(launch?.notificationResponse?.payload, launched: true);
    }
  } catch (_) {
    // Only a measurement; the app opens either way.
  }
}

/// Which reminder brought the reader in: its slot in the fortnight's plan,
/// how many days ahead of planning it was set, and whether it started the
/// app or brought it forward.
void _sayOpened(String? payload, {required bool launched}) {
  if (payload == null || !payload.startsWith('reminder:')) return;
  // The sitting it opens began with a reminder.
  Session.instance.cameFrom('notification');
  final parts = payload.split(':');
  Analytics.capture('reminder opened', {
    'slot': parts.length > 1 ? int.tryParse(parts[1]) : null,
    'planned_for': parts.length > 2 ? parts[2] : null,
    'launched_app': launched,
  });
}

/// Whether permission is already held — without asking. What re-arms the
/// reminder at every launch needs to know this quietly: a permission prompt
/// on the splash screen is the wrong first thing to see.
Future<bool> hasReminderPermission() async {
  await _init();

  final android = _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (android != null) {
    return await android.areNotificationsEnabled() ?? false;
  }

  final ios = _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();
  if (ios != null) {
    final options = await ios.checkPermissions();
    return options?.isEnabled ?? false;
  }
  return false;
}

/// Asks for permission, returning whether it was given.
Future<bool> ensureReminderPermission() async {
  await _init();

  final android = _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (android != null) {
    return await android.requestNotificationsPermission() ?? false;
  }

  final ios = _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();
  if (ios != null) {
    return await ios.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ) ??
        false;
  }
  return false;
}

/// Puts the plan on, replacing whatever was planned before. Cancelling
/// first is what keeps a changed time, or a re-plan, from leaving old
/// ones behind: every reminder the app ever schedules goes through here.
Future<void> armReminders(List<Reminder> plan) async {
  await _init();
  await _plugin.cancelAll();

  // What Android's settings call them; the iPhone shows neither.
  final AppLocalizations l = phoneWords();
  final NotificationDetails details = NotificationDetails(
    android: AndroidNotificationDetails(
      'knowit_daily',
      l.notifyDailyName,
      channelDescription: l.notifyDailyLine,
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    ),
    iOS: const DarwinNotificationDetails(),
  );

  final now = tz.TZDateTime.now(tz.local);
  for (final r in plan) {
    final when = tz.TZDateTime(
      tz.local,
      r.when.year,
      r.when.month,
      r.when.day,
      r.when.hour,
      r.when.minute,
    );
    if (!when.isAfter(now)) continue;
    await _plugin.zonedSchedule(
      r.id,
      r.title,
      r.body,
      when,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.wallClockTime,
      // Which reminder this was, for when it is opened: its slot and the
      // day it was meant for. Nothing it says.
      payload:
          'reminder:${r.id}:${r.when.year}-${r.when.month.toString().padLeft(2, '0')}-${r.when.day.toString().padLeft(2, '0')}',
    );
  }
}

Future<void> disarmReminders() async {
  await _init();
  await _plugin.cancelAll();
}
