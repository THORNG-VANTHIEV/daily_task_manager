import '../../app/constants/app_constants.dart';
import '../../app/utils/date_formatter.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/entities/task_priority.dart';

/// Data Transfer Object for the tasks SQLite table.
class TaskModel extends TaskEntity {
  const TaskModel({
    super.id,
    required super.title,
    required super.description,
    required super.category,
    required super.priority,
    super.dueDate,
    super.reminderTime,
    required super.isCompleted,
    required super.createdAt,
    required super.updatedAt,
  });

  factory TaskModel.fromEntity(TaskEntity entity) => TaskModel(
        id: entity.id,
        title: entity.title,
        description: entity.description,
        category: entity.category,
        priority: entity.priority,
        dueDate: entity.dueDate,
        reminderTime: entity.reminderTime,
        isCompleted: entity.isCompleted,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  factory TaskModel.fromMap(Map<String, dynamic> map) => TaskModel(
        id: map['id'] as int?,
        title: map['title'] as String,
        description: (map['description'] as String?) ?? '',
        category: map['category'] as String,
        priority: TaskPriority.fromValue(map['priority'] as int),
        dueDate: DateFormatter.fromSqlite(map['due_date'] as String?),
        reminderTime: DateFormatter.fromSqlite(map['reminder_time'] as String?),
        isCompleted: (map['is_completed'] as int) == 1,
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: DateTime.parse(map['updated_at'] as String),
      );

  Map<String, dynamic> toMap() => {
        if (id != null) 'id': id,
        'title': title,
        'description': description,
        'category': category,
        'priority': priority.value,
        'due_date': dueDate != null ? DateFormatter.toSqlite(dueDate!) : null,
        'reminder_time':
            reminderTime != null ? DateFormatter.toSqlite(reminderTime!) : null,
        'is_completed': isCompleted ? 1 : 0,
        'created_at': DateFormatter.toSqlite(createdAt),
        'updated_at': DateFormatter.toSqlite(updatedAt),
      };

  static String get table => AppConstants.tasksTable;
}
