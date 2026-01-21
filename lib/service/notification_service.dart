import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:permission_handler/permission_handler.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone
    tz.initializeTimeZones();

    // Android initialization settings
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    // iOS initialization settings
    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings);
    _initialized = true;
  }

  Future<bool> requestPermissions() async {
    if (await Permission.notification.isGranted) {
      return true;
    }

    final status = await Permission.notification.request();
    return status.isGranted;
  }

  Future<void> schedulePeriodReminder(DateTime periodDate) async {
    await _notifications.cancel(1); // Cancel existing period reminder

    // Schedule notification 1 day before period
    final notificationDate = periodDate.subtract(const Duration(days: 1));
    final scheduledDate = tz.TZDateTime.from(
      DateTime(
        notificationDate.year,
        notificationDate.month,
        notificationDate.day,
        9, // 9 AM
      ),
      tz.local,
    );

    // Only schedule if the date is in the future
    if (scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
      await _notifications.zonedSchedule(
        1, // Notification ID
        'Period Reminder 🩸',
        'Your period is expected tomorrow. Tap to log when it starts.',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'period_reminders',
            'Period Reminders',
            channelDescription: 'Notifications for upcoming periods',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> scheduleFertileWindowAlert(DateTime fertileWindowStart) async {
    await _notifications.cancel(2); // Cancel existing fertile window alert

    final scheduledDate = tz.TZDateTime.from(
      DateTime(
        fertileWindowStart.year,
        fertileWindowStart.month,
        fertileWindowStart.day,
        9, // 9 AM
      ),
      tz.local,
    );

    if (scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
      await _notifications.zonedSchedule(
        2,
        'Fertile Window Started 💚',
        'You\'re entering your fertile window. Good luck!',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'fertile_window',
            'Fertile Window Alerts',
            channelDescription: 'Notifications for fertile window',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> scheduleOvulationDayAlert(DateTime ovulationDate) async {
    await _notifications.cancel(3); // Cancel existing ovulation alert

    final scheduledDate = tz.TZDateTime.from(
      DateTime(
        ovulationDate.year,
        ovulationDate.month,
        ovulationDate.day,
        9, // 9 AM
      ),
      tz.local,
    );

    if (scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
      await _notifications.zonedSchedule(
        3,
        'Ovulation Day 🥚',
        'Today is your predicted ovulation day!',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'ovulation_day',
            'Ovulation Day',
            channelDescription: 'Notifications for ovulation day',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  Future<void> scheduleDailyMoodReminder() async {
    await _notifications.cancel(4); // Cancel existing daily reminder

    // Schedule daily repeating notification at 9 AM
    await _notifications.zonedSchedule(
      4,
      'Daily Check-in 📝',
      'How are you feeling today? Log your mood and symptoms.',
      _nextInstanceOfTime(9, 0), // 9:00 AM
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_mood',
          'Daily Mood Reminders',
          channelDescription: 'Daily reminders to log mood and symptoms',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
    );
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    // If the scheduled time has already passed today, schedule for tomorrow
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    return scheduledDate;
  }

  Future<void> cancelPeriodReminder() async {
    await _notifications.cancel(1);
  }

  Future<void> cancelFertileWindowAlert() async {
    await _notifications.cancel(2);
  }

  Future<void> cancelOvulationDayAlert() async {
    await _notifications.cancel(3);
  }

  Future<void> cancelDailyMoodReminder() async {
    await _notifications.cancel(4);
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
