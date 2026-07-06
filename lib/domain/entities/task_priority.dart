/// Priority levels for a task.
enum TaskPriority {
  low,
  medium,
  high;

  /// Human-readable label.
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Low';
      case TaskPriority.medium:
        return 'Medium';
      case TaskPriority.high:
        return 'High';
    }
  }

  /// Integer value stored in SQLite.
  int get value {
    switch (this) {
      case TaskPriority.low:
        return 0;
      case TaskPriority.medium:
        return 1;
      case TaskPriority.high:
        return 2;
    }
  }

  /// Convert integer to [TaskPriority].
  static TaskPriority fromValue(int value) {
    switch (value) {
      case 1:
        return TaskPriority.medium;
      case 2:
        return TaskPriority.high;
      default:
        return TaskPriority.low;
    }
  }
}
