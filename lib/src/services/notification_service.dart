
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../models/habit.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      ),
    );
    await _plugin.initialize(initializationSettings);

    // Android 13+ notifications permission
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  int _idForHabit(String habitId) => habitId.hashCode & 0x7FFFFFFF;

  Future<void> scheduleDailyReminder(Habit h) async {
    if (h.reminder == null) return;

    // Parse "HH:mm"
    final parts = h.reminder!.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);

    // Create platform-specific details bundled into NotificationDetails
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'habit_reminders',
        'Habit Reminders',
        channelDescription: 'Daily reminders for your habits',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      // Darwin (iOS/macOS)
      iOS: const DarwinNotificationDetails(),
    );

    // Next occurrence today at local time (roll to tomorrow if past)
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      _idForHabit(h.id),
      '${h.icon} ${h.name}',
      'Time to check-in',
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.wallClockTime,
      // Repeat daily at the same time
      matchDateTimeComponents: DateTimeComponents.time,
      // payload: 'optional',
    );
  }

  Future<void> cancelReminder(String habitId) async {
    await _plugin.cancel(_idForHabit(habitId));
  }
}
