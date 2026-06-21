import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'package:wordquest/core/utils/app_logger.dart';

class NotificationPreference {
  const NotificationPreference({
    required this.enabled,
    required this.hour,
    required this.minute,
  });

  static const defaultValue = NotificationPreference(
    enabled: false,
    hour: 20,
    minute: 0,
  );

  final bool enabled;
  final int hour;
  final int minute;

  String get label {
    if (!enabled) {
      return 'Disabled';
    }

    final suffix = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    final displayMinute = minute.toString().padLeft(2, '0');
    return 'Daily $displayHour:$displayMinute $suffix';
  }
}

class NotificationService {
  NotificationService._();

  static const int _dailyReminderId = 1001;
  static const String _enabledKey = 'daily_notification_enabled';
  static const String _hourKey = 'daily_notification_hour';
  static const String _minuteKey = 'daily_notification_minute';
  static const String _channelId = 'wordquest_daily_reminders';
  static const String _channelName = 'Daily reminders';
  static const String _channelDescription =
      'Reminders to continue learning with WordQuest.';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    tz.initializeTimeZones();
    await _configureLocalTimezone();

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _plugin.initialize(initializationSettings);
    _initialized = true;

    final preference = await loadPreference();
    if (preference.enabled && await _notificationsAllowed()) {
      try {
        await _scheduleDailyReminder(preference.hour, preference.minute);
      } on PlatformException catch (error) {
        AppLogger.log('Could not restore daily notification: $error');
      }
    }
  }

  static Future<NotificationPreference> loadPreference() async {
    final prefs = await SharedPreferences.getInstance();
    return NotificationPreference(
      enabled:
          prefs.getBool(_enabledKey) ??
          NotificationPreference.defaultValue.enabled,
      hour: prefs.getInt(_hourKey) ?? NotificationPreference.defaultValue.hour,
      minute:
          prefs.getInt(_minuteKey) ??
          NotificationPreference.defaultValue.minute,
    );
  }

  static Future<bool> scheduleDailyReminder(int hour, int minute) async {
    await initialize();

    final hasPermission = await _requestPermissions();
    if (!hasPermission) {
      return false;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, true);
    await prefs.setInt(_hourKey, hour);
    await prefs.setInt(_minuteKey, minute);

    try {
      await _scheduleDailyReminder(hour, minute);
      return true;
    } on PlatformException catch (error) {
      AppLogger.log('Could not schedule daily notification: $error');
      return false;
    }
  }

  static Future<void> _scheduleDailyReminder(int hour, int minute) async {
    await _plugin.cancel(_dailyReminderId);
    await _plugin.zonedSchedule(
      _dailyReminderId,
      'WordQuest',
      'Time for your daily word practice.',
      _nextReminderTime(hour, minute),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> disableDailyReminder() async {
    await initialize();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_enabledKey, false);
    await _plugin.cancel(_dailyReminderId);
  }

  static Future<bool> _requestPermissions() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final androidGranted = await androidPlugin
        ?.requestNotificationsPermission();
    final exactAlarmGranted = await androidPlugin
        ?.requestExactAlarmsPermission();

    final iosPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >();
    final iosGranted = await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );

    return (androidGranted ?? true) &&
        (exactAlarmGranted ?? true) &&
        (iosGranted ?? true);
  }

  static Future<bool> _notificationsAllowed() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final androidGranted = await androidPlugin?.areNotificationsEnabled();

    return androidGranted ?? true;
  }

  static tz.TZDateTime _nextReminderTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (!scheduledDate.isAfter(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  static Future<void> _configureLocalTimezone() async {
    try {
      final timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));
    } catch (error) {
      AppLogger.log('Could not configure notification timezone: $error');
    }
  }
}
