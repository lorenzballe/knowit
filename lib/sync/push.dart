import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../cloud.dart';

/// Whether this phone will accept notifications, and its address if it will.
///
/// The permission is asked for once, and deliberately late: iOS gives an app
/// exactly one prompt, and a reader who says no on the first launch can only
/// undo it in the system settings, which nobody does. Asked after a first day
/// is finished, the question has an answer the reader can weigh — they know
/// what the app is by then, and they have a streak to protect.
class Push {
  Push({this.messagingOverride});

  /// The app's one asker: a singleton for the reason the store is one, since
  /// FirebaseMessaging is a singleton itself and there is only the one
  /// prompt to put. Tests replace it rather than receive it.
  static Push instance = Push();

  @visibleForTesting
  static void useForTest(Push value) => instance = value;

  /// Stands in for FirebaseMessaging, which is a singleton and cannot be
  /// faked. Null in the app.
  final FirebaseMessaging? messagingOverride;

  FirebaseMessaging? get _messaging =>
      messagingOverride ?? (Cloud.ready ? FirebaseMessaging.instance : null);

  /// Whether this build can put the question to the system at all: a phone
  /// with Firebase running. Without it [ask] answers at once and shows
  /// nothing, so nothing should lead the reader up to it.
  bool get canAsk => _messaging != null;

  /// The address to send to, once there is one.
  String? token;

  /// Whether the last [ask] found the reader willing: null before it has
  /// answered. Apart from the token, which a phone that agreed may still
  /// fail to hand over — offline, or before Apple's servers have replied.
  bool? allowed;

  /// Whether the last [ask] could not show the system's prompt at all: the
  /// phone puts it once, and this one had been refused before. Only its
  /// settings can change it then.
  bool blocked = false;

  /// An answer that comes back quicker than this was given by no hand.
  static const Duration _byHand = Duration(milliseconds: 500);

  static bool _yes(NotificationSettings s) =>
      s.authorizationStatus == AuthorizationStatus.authorized ||
      s.authorizationStatus == AuthorizationStatus.provisional;

  /// Asks, once. Returns the token if the reader agreed and one came back.
  ///
  /// Never throws: a phone that will not hand over a token is a reader who
  /// gets no notifications, not an app that breaks.
  Future<String?> ask() async {
    final FirebaseMessaging? messaging = _messaging;
    allowed = null;
    blocked = false;
    if (messaging == null) return null;
    try {
      final Stopwatch taken = Stopwatch()..start();
      final NotificationSettings settings = await messaging.requestPermission();
      allowed = _yes(settings);
      if (!allowed!) {
        blocked = taken.elapsed < _byHand;
        return null;
      }
      return token = await messaging.getToken();
    } catch (error) {
      debugPrint('Could not register for notifications: $error');
      return null;
    }
  }

  /// Picks the token up again on later launches, without asking anything.
  /// A token can be reissued by the system, and one that has changed is one
  /// the server can no longer reach.
  Future<String?> refresh() async {
    final FirebaseMessaging? messaging = _messaging;
    if (messaging == null) return null;
    try {
      final NotificationSettings settings = await messaging
          .getNotificationSettings();
      if (!_yes(settings)) return null;
      return token = await messaging.getToken();
    } catch (error) {
      debugPrint('Could not refresh the notification token: $error');
      return null;
    }
  }
}
