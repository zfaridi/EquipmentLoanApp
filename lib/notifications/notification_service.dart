import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:equipment_loan_v1_starter_app/model/loan.dart';

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static const bool demoMode = false;

  static Future<void> initialise() async {
    tz.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: DarwinInitializationSettings(),
      macOS: DarwinInitializationSettings(),
    );

    await _notifications.initialize(
      settings: settings,
    );
  }

  static Future<bool> requestPermissions() async {
    final android = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (android == null) return true;

    final allowed = await android.requestNotificationsPermission();

    if (allowed != true) return false;

    final exactAllowed = await android.requestExactAlarmsPermission();

    return exactAllowed == true;
  }

  static Future<void> scheduleReminder(
    Loan loan,
    String itemName,
  ) async {
    final reminderTime = demoMode
        ? DateTime.now().add(const Duration(seconds: 30))
        : loan.dueDateTime.subtract(const Duration(hours: 1)); //calculates notification time

    if (!reminderTime.isAfter(DateTime.now())) return;

    final notificationId = getNotificationId(loan.loanId);

    await _notifications.zonedSchedule( 
      id: notificationId,
      title: 'Equipment Return Reminder',
      body: demoMode
          ? '$itemName is due for return soon.'
          : '$itemName is due for return in one hour.',

      scheduledDate: tz.TZDateTime.from(reminderTime, tz.UTC),

      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'loan_reminders',
          'Loan Reminders',
          channelDescription: 'Equipment return reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),

        iOS: DarwinNotificationDetails(),
        macOS: DarwinNotificationDetails(),
      ),

      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      payload: loan.loanId,
    );
  }

  static int getNotificationId(String loanId) {
    return int.parse(
      loanId.substring(0, 8),
      radix: 16,
    ) & 0x7fffffff;
  }

  static Future<void> cancelReminder(Loan loan) async {
    await _notifications.cancel(
      id: getNotificationId(loan.loanId),
    );
  }
}