// Notification Service - handles local notifications for task reminders
// Simple, non-intrusive notifications - no pressure, just gentle reminders

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  // Initialize the notification service
  Future<void> init() async {
    if (_isInitialized) return;

    // Initialize timezone data
    tz.initializeTimeZones();

    // Android initialization settings
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    // Combined initialization settings
    const initSettings = InitializationSettings(android: androidSettings);

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    _isInitialized = true;
  }

  // Handle notification tap
  void _onNotificationTapped(NotificationResponse response) {
    // Just open the app - no complex navigation
    // The app's simple nature means we just go to home
  }

  // Schedule a task reminder
  Future<void> scheduleTaskReminder({
    required String taskId,
    required String taskText,
    required DateTime reminderTime,
  }) async {
    // Create a unique notification ID from task ID
    final notificationId = taskId.hashCode.abs() % 100000;

    // Notification details
    const androidDetails = AndroidNotificationDetails(
      'task_reminders',
      'Task Reminders',
      channelDescription: 'Gentle reminders for your tasks',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      styleInformation: BigTextStyleInformation(''),
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    // Schedule the notification
    await _notifications.zonedSchedule(
      notificationId,
      'Gentle Reminder',
      taskText,
      tz.TZDateTime.from(reminderTime, tz.local),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  // Cancel a specific reminder
  Future<void> cancelReminder(String taskId) async {
    final notificationId = taskId.hashCode.abs() % 100000;
    await _notifications.cancel(notificationId);
  }

  // Cancel all reminders
  Future<void> cancelAllReminders() async {
    await _notifications.cancelAll();
  }

  // Schedule evening reflection prompt
  Future<void> scheduleReflectionPrompt({
    required int hour,
    required int minute,
  }) async {
    const notificationId = 999999; // Reserved ID for reflection

    const androidDetails = AndroidNotificationDetails(
      'reflection_prompts',
      'Reflection Prompts',
      channelDescription: 'Daily reflection check-ins',
      importance: Importance.low,
      priority: Priority.low,
    );

    const notificationDetails = NotificationDetails(android: androidDetails);

    // Schedule for today if time hasn't passed, otherwise tomorrow
    final now = DateTime.now();
    var scheduledTime = DateTime(now.year, now.month, now.day, hour, minute);
    if (scheduledTime.isBefore(now)) {
      scheduledTime = scheduledTime.add(const Duration(days: 1));
    }

    await _notifications.zonedSchedule(
      notificationId,
      'How was your day?',
      'Take a moment to reflect',
      tz.TZDateTime.from(scheduledTime, tz.local),
      notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time, // Repeat daily
    );
  }
}
