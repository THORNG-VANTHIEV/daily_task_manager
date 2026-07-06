/// App-wide constants — no magic strings or numbers elsewhere.
class AppConstants {
  AppConstants._();

  // App info
  static const String appName = 'Daily Task Manager';
  static const String appVersion = '1.0.0';

  // Database
  static const String dbName = 'daily_task_manager.db';
  static const int dbVersion = 1;
  static const String tasksTable = 'tasks';
  static const String categoriesTable = 'categories';

  // Default categories
  static const List<String> defaultCategories = [
    'Personal',
    'Work',
    'Study',
    'Health',
    'Finance',
    'Others',
  ];

  // Validation
  static const int taskTitleMinLength = 3;

  // Notification IDs
  static const int dailyReminderNotificationId = 0;
  static const int taskReminderBaseId = 1000;
  static const int dueDateReminderBaseId = 2000;
  static const String dailyReminderChannelId = 'daily_reminder';
  static const String taskReminderChannelId = 'task_reminder';
  static const String dueDateChannelId = 'due_date_reminder';
  static const String dailyReminderChannelName = 'Daily Reminder';
  static const String taskReminderChannelName = 'Task Reminder';
  static const String dueDateChannelName = 'Due Date Reminder';

  // Animation durations
  static const int splashDurationMs = 2000;
  static const int animationDurationMs = 300;

  // Pagination / list
  static const int pageSize = 50;

  // Shared pref keys (future use)
  static const String themeKey = 'theme_mode';
}
