import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  static const int dailyReminderId = 1001;
  static const int streakRiskId = 1002;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      const android = AndroidInitializationSettings('@drawable/ic_launcher_vector');
      const settings = InitializationSettings(android: android);
      await _plugin.initialize(settings);
      _initialized = true;
    } catch (e) {
      debugPrint('Notification init error: $e');
    }
  }

  Future<void> requestPermissions() async {
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
    required bool isArabic,
  }) async {
    try {
      await init();
      await _plugin.zonedSchedule(
        dailyReminderId,
        isArabic ? 'مسار الطب — وقت المراجعة!' : 'MedLingo AR — Time to Study!',
        isArabic
            ? 'خصص 5 دقائق اليوم لإتقان مصطلحاتك الطبية والحفاظ على سلسلتك.'
            : 'Take 5 minutes today to practice medical terms and keep your streak.',
        _nextInstanceOfTime(hour, minute),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'daily_study',
            'Daily Study Reminders',
            importance: Importance.defaultImportance,
            priority: Priority.defaultPriority,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    } catch (e) {
      debugPrint('Schedule daily reminder error: $e');
    }
  }

  Future<void> scheduleStreakRiskIfNeeded({
    required bool goalMetToday,
    required int currentStreak,
    required bool isArabic,
  }) async {
    try {
      await init();
      if (goalMetToday || currentStreak <= 0) {
        await _plugin.cancel(streakRiskId);
        return;
      }
      await _plugin.zonedSchedule(
        streakRiskId,
        isArabic ? 'سلسلتك في خطر!' : 'Your streak is at risk!',
        isArabic
            ? 'أكمل هدفك اليومي للحفاظ على سلسلة $currentStreak يوم.'
            : 'Complete your daily goal to save your $currentStreak-day streak.',
        _nextInstanceOfTime(22, 30),
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'streak_risk',
            'Streak Alerts',
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Schedule streak risk error: $e');
    }
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  return NotificationService();
});
