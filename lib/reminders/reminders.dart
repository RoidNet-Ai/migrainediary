import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// The daily reminder, behind an interface so the settings screen can be tested
/// without a phone, a notification channel or a permission dialog.
abstract class Reminders {
  /// Asks for the notification permission and reports whether it was granted.
  /// Called when the person turns the reminder on, never at launch.
  Future<bool> askPermission();

  /// Replaces the daily reminder with one at [minutes] after midnight.
  Future<void> scheduleDaily({
    required int minutes,
    required String title,
    required String body,
  });

  Future<void> cancel();
}

/// Nothing to do: used where there is no notification surface, and in tests.
class NoReminders implements Reminders {
  const NoReminders();

  @override
  Future<bool> askPermission() async => false;

  @override
  Future<void> scheduleDaily({
    required int minutes,
    required String title,
    required String body,
  }) async {}

  @override
  Future<void> cancel() async {}
}

/// One notification a day, at a time the person picked.
///
/// Inexact scheduling on purpose: a reminder that may arrive a few minutes late
/// needs no exact-alarm permission, and an exact alarm is a permission a diary
/// has no business asking for.
class LocalReminders implements Reminders {
  LocalReminders({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const int _id = 1;
  static const String _channelId = 'daily_reminder';

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    final name = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(name.identifier));
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> askPermission() async {
    await _init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      return await android.requestNotificationsPermission() ?? false;
    }
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      return await ios.requestPermissions(alert: true, sound: true) ?? false;
    }
    return false;
  }

  @override
  Future<void> scheduleDaily({
    required int minutes,
    required String title,
    required String body,
  }) async {
    await _init();
    await _plugin.cancel(id: _id);
    await _plugin.zonedSchedule(
      id: _id,
      title: title,
      body: body,
      scheduledDate: _nextOccurrence(minutes),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Daily reminder',
          channelDescription: 'One reminder a day to fill the diary',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  @override
  Future<void> cancel() async {
    await _init();
    await _plugin.cancel(id: _id);
  }

  /// The next time the clock reads [minutes] after midnight: today if it has not
  /// passed yet, tomorrow if it has.
  static tz.TZDateTime _nextOccurrence(int minutes) {
    final now = tz.TZDateTime.now(tz.local);
    var next = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return next;
  }
}

final remindersProvider = Provider<Reminders>((ref) => LocalReminders());
