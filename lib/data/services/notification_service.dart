import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

import '../../app/constants/app_constants.dart';
import '../../domain/entities/task_entity.dart';

/// Isolated, reusable notification service.
/// Handles daily reminders, task reminders, and due-date reminders.
class NotificationService {
  NotificationService._();
  static final NotificationService _instance = NotificationService._();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  // ── Init ─────────────────────────────────────────────────────────────────

  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone data
    tz.initializeTimeZones();
    final String tzName = DateTime.now().timeZoneName;
    try {
      tz.setLocalLocation(tz.getLocation(tzName));
    } catch (_) {
      // Fall back to UTC if the timezone name isn't recognised
      tz.setLocalLocation(tz.UTC);
    }

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _createChannels();
    _initialized = true;
  }

  Future<void> _createChannels() async {
    const dailyChannel = AndroidNotificationChannel(
      AppConstants.dailyReminderChannelId,
      AppConstants.dailyReminderChannelName,
      description: 'Daily morning reminder to check your tasks',
      importance: Importance.high,
    );
    const taskChannel = AndroidNotificationChannel(
      AppConstants.taskReminderChannelId,
      AppConstants.taskReminderChannelName,
      description: 'Reminders for specific tasks',
      importance: Importance.high,
    );
    const dueDateChannel = AndroidNotificationChannel(
      AppConstants.dueDateChannelId,
      AppConstants.dueDateChannelName,
      description: 'Reminders when tasks are due',
      importance: Importance.max,
    );

    final androidPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(dailyChannel);
    await androidPlugin?.createNotificationChannel(taskChannel);
    await androidPlugin?.createNotificationChannel(dueDateChannel);

    // Request permission on Android 13+
    await androidPlugin?.requestNotificationsPermission();
    await androidPlugin?.requestExactAlarmsPermission();

    // Request permission on iOS
    final iosPlugin =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    await iosPlugin?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  // ── Daily reminder ───────────────────────────────────────────────────────

  Future<void> scheduleDailyReminder({
    required int hour,
    required int minute,
  }) async {
    await _plugin.periodicallyShow(
      AppConstants.dailyReminderNotificationId,
      'Good morning! 🌅',
      'Check your tasks for today.',
      RepeatInterval.daily,
      _buildDetails(AppConstants.dailyReminderChannelId),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> cancelDailyReminder() async {
    await _plugin.cancel(AppConstants.dailyReminderNotificationId);
  }

  // ── Task reminder ────────────────────────────────────────────────────────

  Future<void> scheduleTaskReminder(TaskEntity task) async {
    if (task.id == null || task.reminderTime == null) return;
    if (task.reminderTime!.isBefore(DateTime.now())) return;

    final id = AppConstants.taskReminderBaseId + task.id!;
    await _plugin.zonedSchedule(
      id,
      '⏰ Reminder: ${task.title}',
      task.description.isNotEmpty ? task.description : 'Task reminder',
      _toTZDateTime(task.reminderTime!),
      _buildDetails(AppConstants.taskReminderChannelId),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelTaskReminder(int taskId) async {
    await _plugin.cancel(AppConstants.taskReminderBaseId + taskId);
  }

  // ── Due-date reminder ────────────────────────────────────────────────────

  Future<void> scheduleDueDateReminder(TaskEntity task) async {
    if (task.id == null || task.dueDate == null) return;
    final reminderAt = task.dueDate!.subtract(const Duration(hours: 1));
    if (reminderAt.isBefore(DateTime.now())) return;

    final id = AppConstants.dueDateReminderBaseId + task.id!;
    await _plugin.zonedSchedule(
      id,
      '📅 Due soon: ${task.title}',
      'This task is due in 1 hour.',
      _toTZDateTime(reminderAt),
      _buildDetails(AppConstants.dueDateChannelId),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelDueDateReminder(int taskId) async {
    await _plugin.cancel(AppConstants.dueDateReminderBaseId + taskId);
  }

  Future<void> cancelAllRemindersForTask(int taskId) async {
    await Future.wait([
      cancelTaskReminder(taskId),
      cancelDueDateReminder(taskId),
    ]);
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  NotificationDetails _buildDetails(String channelId) => NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelId,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

  /// Converts a [DateTime] to a timezone-aware [tz.TZDateTime] in local time.
  tz.TZDateTime _toTZDateTime(DateTime dateTime) {
    return tz.TZDateTime.from(dateTime, tz.local);
  }

  void _onNotificationTap(NotificationResponse response) {
    // Navigation on tap can be wired here via Get.toNamed.
  }
}
